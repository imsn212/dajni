// barn3d_scene.js — Three.js r147 3D Barn Ventilation Scene (Pro Upgrade)
// Supports: real flap angles, brooding curtains, dead-zone floor layer, 3D arc particle trajectories, and Raycaster tap events
(function () {
  var wrap = document.getElementById('canvas-wrap');
  var scene = new THREE.Scene();
  scene.background = new THREE.Color(0x0d1117);
  scene.fog = new THREE.FogExp2(0x0d1117, 0.0025);

  var camera = new THREE.PerspectiveCamera(48, wrap.clientWidth / Math.max(1, wrap.clientHeight), 0.5, 600);
  camera.position.set(45, 22, 30);

  var renderer = new THREE.WebGLRenderer({ antialias: true });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
  renderer.setSize(wrap.clientWidth, Math.max(1, wrap.clientHeight));
  wrap.appendChild(renderer.domElement);

  var controls = new THREE.OrbitControls(camera, renderer.domElement);
  controls.enableDamping = true;
  controls.dampingFactor = 0.08;
  controls.maxPolarAngle = Math.PI * 0.48;

  scene.add(new THREE.AmbientLight(0xcbd5e1, 0.72));
  var dirLight = new THREE.DirectionalLight(0xffffff, 0.9);
  dirLight.position.set(40, 60, 30);
  scene.add(dirLight);

  var ground = new THREE.Mesh(
    new THREE.PlaneGeometry(500, 500),
    new THREE.MeshLambertMaterial({ color: 0x111827 })
  );
  ground.rotation.x = -Math.PI / 2;
  ground.position.y = -0.05;
  scene.add(ground);

  var barnGroup = new THREE.Group();
  scene.add(barnGroup);

  var roofMesh = null;
  var fanBlades = [];
  var padMeshes = [];
  var clickables = [];
  var birdMesh = null;
  var particlePoints = null;
  var particlePos = null;
  var particleAge = null;
  var currentPayload = null;
  var currentLayer = 'te';
  var showRoof = true;
  var cameraInitialized = false;

  var raycaster = new THREE.Raycaster();
  var pointerDownPos = { x: 0, y: 0 };

  renderer.domElement.addEventListener('pointerdown', function (ev) {
    pointerDownPos.x = ev.clientX;
    pointerDownPos.y = ev.clientY;
  });

  renderer.domElement.addEventListener('pointerup', function (ev) {
    var dx = ev.clientX - pointerDownPos.x;
    var dy = ev.clientY - pointerDownPos.y;
    if (Math.sqrt(dx * dx + dy * dy) > 6) return;
    if (clickables.length === 0) return;

    var rect = renderer.domElement.getBoundingClientRect();
    var mouse = new THREE.Vector2(
      ((ev.clientX - rect.left) / rect.width) * 2 - 1,
      -((ev.clientY - rect.top) / rect.height) * 2 + 1
    );
    raycaster.setFromCamera(mouse, camera);
    var hits = raycaster.intersectObjects(clickables, true);
    if (hits.length > 0) {
      var obj = hits[0].object;
      while (obj && (!obj.userData || !obj.userData.type)) {
        obj = obj.parent;
      }
      if (obj && obj.userData && obj.userData.type) {
        var msg = obj.userData.type + ':' + obj.userData.index;
        if (typeof DajniChannel !== 'undefined') {
          DajniChannel.postMessage(msg);
        }
      }
    }
  });

  function samplePalette(val, stops) {
    if (!stops || stops.length === 0) return [0.13, 0.77, 0.37];
    if (val <= stops[0].v) return stops[0].c;
    if (val >= stops[stops.length - 1].v) return stops[stops.length - 1].c;
    for (var i = 0; i < stops.length - 1; i++) {
      var a = stops[i], b = stops[i + 1];
      if (val >= a.v && val <= b.v) {
        var t = (val - a.v) / Math.max(1e-6, b.v - a.v);
        return [
          a.c[0] + (b.c[0] - a.c[0]) * t,
          a.c[1] + (b.c[1] - a.c[1]) * t,
          a.c[2] + (b.c[2] - a.c[2]) * t
        ];
      }
    }
    return stops[stops.length - 1].c;
  }

  function clearGroup() {
    while (barnGroup.children.length > 0) {
      var ch = barnGroup.children[0];
      barnGroup.remove(ch);
      if (ch.geometry) ch.geometry.dispose();
    }
    fanBlades = [];
    padMeshes = [];
    clickables = [];
    roofMesh = null;
    birdMesh = null;
    particlePoints = null;
  }

  function buildScene(p) {
    currentPayload = p;
    clearGroup();

    var L = p.barn.L, W = p.barn.W, H = p.barn.H, ridge = p.barn.ridge || 1.2;
    var halfL = L / 2, halfW = W / 2;

    // 1. Floor Heatmap DataTexture (supports t, te, rh, speed, dead)
    var g = p.grid;
    var nx = g.nx, ny = g.ny;
    var arr = g[currentLayer] || g.te || g.t;
    var data = new Uint8Array(nx * ny * 4);
    for (var j = 0; j < ny; j++) {
      for (var i = 0; i < nx; i++) {
        var idx = j * nx + i;
        var val = (arr && arr[idx] !== undefined ? arr[idx] : 0) / 10.0;
        var rgb = samplePalette(val, p.palette);
        var o = idx * 4;
        data[o] = Math.round(rgb[0] * 255);
        data[o + 1] = Math.round(rgb[1] * 255);
        data[o + 2] = Math.round(rgb[2] * 255);
        data[o + 3] = 255;
      }
    }
    var tex = new THREE.DataTexture(data, nx, ny, THREE.RGBAFormat);
    tex.magFilter = THREE.LinearFilter;
    tex.minFilter = THREE.LinearFilter;
    tex.needsUpdate = true;

    var domLen = nx * g.dx;
    var floorGeo = new THREE.PlaneGeometry(domLen, W);
    var floorMat = new THREE.MeshBasicMaterial({ map: tex, side: THREE.DoubleSide });
    var floorMesh = new THREE.Mesh(floorGeo, floorMat);
    floorMesh.rotation.x = -Math.PI / 2;
    floorMesh.position.set(g.x0 + domLen / 2 - halfL, 0.01, 0);
    barnGroup.add(floorMesh);

    // 2. Brooding curtains (semi-transparent)
    if (p.brooding && p.brooding.active) {
      var curtainMat = new THREE.MeshLambertMaterial({
        color: 0xf59e0b,
        transparent: true,
        opacity: 0.35,
        side: THREE.DoubleSide
      });
      if (p.brooding.x0 > 0.2) {
        var c0 = new THREE.Mesh(new THREE.PlaneGeometry(W, H), curtainMat);
        c0.rotation.y = Math.PI / 2;
        c0.position.set(p.brooding.x0 - halfL, H / 2, 0);
        barnGroup.add(c0);
      }
      if (p.brooding.x1 < L - 0.2) {
        var c1 = new THREE.Mesh(new THREE.PlaneGeometry(W, H), curtainMat);
        c1.rotation.y = Math.PI / 2;
        c1.position.set(p.brooding.x1 - halfL, H / 2, 0);
        barnGroup.add(c1);
      }
    }

    // 3. Walls & Windows (real angleDeg rotation + clickable flaps)
    var wallMat = new THREE.MeshLambertMaterial({ color: 0x475569 });
    var endWall = new THREE.Mesh(new THREE.BoxGeometry(0.25, H, W), wallMat);
    endWall.position.set(halfL, H / 2, 0);
    barnGroup.add(endWall);

    var frontWall = new THREE.Mesh(new THREE.BoxGeometry(0.25, H, W), wallMat);
    frontWall.position.set(-halfL, H / 2, 0);
    barnGroup.add(frontWall);

    function buildSideWall(sideName, zPos) {
      var sideWins = (p.windows || []).filter(function (w) { return w.side === sideName; })
        .sort(function (a, b) { return a.x0 - b.x0; });
      var cursor = 0;
      sideWins.forEach(function (w, localIdx) {
        if (w.x0 > cursor + 0.05) {
          var segLen = w.x0 - cursor;
          var seg = new THREE.Mesh(new THREE.BoxGeometry(segLen, H, 0.22), wallMat);
          seg.position.set(cursor + segLen / 2 - halfL, H / 2, zPos);
          barnGroup.add(seg);
        }
        if (w.sill > 0.05) {
          var bot = new THREE.Mesh(new THREE.BoxGeometry(w.w, w.sill, 0.22), wallMat);
          bot.position.set(w.x0 + w.w / 2 - halfL, w.sill / 2, zPos);
          barnGroup.add(bot);
        }
        var topH = H - (w.sill + w.h);
        if (topH > 0.05) {
          var top = new THREE.Mesh(new THREE.BoxGeometry(w.w, topH, 0.22), wallMat);
          top.position.set(w.x0 + w.w / 2 - halfL, w.sill + w.h + topH / 2, zPos);
          barnGroup.add(top);
        }
        var deg = (w.angleDeg !== undefined) ? w.angleDeg : ((w.open || 0) * 0.6);
        var flap = new THREE.Mesh(
          new THREE.BoxGeometry(w.w, w.h, 0.08),
          new THREE.MeshLambertMaterial({ color: deg > 0.5 ? 0x38bdf8 : 0x334155, transparent: true, opacity: 0.85 })
        );
        var ang = (deg * Math.PI / 180.0) * (sideName === 'left' ? 1 : -1);
        flap.rotation.x = ang;
        flap.position.set(w.x0 + w.w / 2 - halfL, w.sill + w.h / 2, zPos);
        flap.userData = { type: 'window', index: (w.id !== undefined ? w.id : localIdx) };
        barnGroup.add(flap);
        clickables.push(flap);

        cursor = w.x0 + w.w;
      });
      if (cursor < L - 0.05) {
        var tailLen = L - cursor;
        var tail = new THREE.Mesh(new THREE.BoxGeometry(tailLen, H, 0.22), wallMat);
        tail.position.set(cursor + tailLen / 2 - halfL, H / 2, zPos);
        barnGroup.add(tail);
      }
    }
    buildSideWall('left', -halfW);
    buildSideWall('right', halfW);

    // 4. Semi-transparent pitched roof
    var roofGeo = new THREE.BufferGeometry();
    var rVerts = new Float32Array([
      -halfL, H, -halfW,   halfL, H, -halfW,   halfL, H + ridge, 0,
      -halfL, H, -halfW,   halfL, H + ridge, 0, -halfL, H + ridge, 0,
      -halfL, H, halfW,    halfL, H + ridge, 0,  halfL, H, halfW,
      -halfL, H, halfW,   -halfL, H + ridge, 0,  halfL, H + ridge, 0
    ]);
    roofGeo.setAttribute('position', new THREE.BufferAttribute(rVerts, 3));
    roofGeo.computeVertexNormals();
    roofMesh = new THREE.Mesh(
      roofGeo,
      new THREE.MeshLambertMaterial({ color: 0x94a3b8, transparent: true, opacity: 0.20, side: THREE.DoubleSide })
    );
    roofMesh.visible = showRoof;
    barnGroup.add(roofMesh);

    // 5. Exhaust Fans (clickable)
    (p.fans || []).forEach(function (f, fi) {
      var r = f.d / 2;
      var frame = new THREE.Mesh(
        new THREE.TorusGeometry(r, 0.08, 8, 24),
        new THREE.MeshLambertMaterial({ color: f.on ? 0x22c55e : 0x475569 })
      );
      var hitDisc = new THREE.Mesh(
        new THREE.CircleGeometry(r, 16),
        new THREE.MeshBasicMaterial({ transparent: true, opacity: 0.01, side: THREE.DoubleSide })
      );
      var blades = new THREE.Group();
      var bMat = new THREE.MeshLambertMaterial({ color: 0x38bdf8 });
      for (var k = 0; k < 3; k++) {
        var b = new THREE.Mesh(new THREE.BoxGeometry(r * 1.4, 0.12, 0.04), bMat);
        b.rotation.z = k * (Math.PI * 2 / 3);
        blades.add(b);
      }
      var fg = new THREE.Group();
      fg.add(frame);
      fg.add(hitDisc);
      fg.add(blades);
      fg.userData = { type: 'fan', index: (f.id !== undefined ? f.id : fi) };
      if (f.wall === 'end') {
        fg.rotation.y = Math.PI / 2;
        fg.position.set(halfL - 0.15, Math.max(r + 0.1, H * 0.45), f.y - halfW);
      } else {
        fg.position.set(f.x - halfL, Math.max(r + 0.1, H * 0.45), f.wall === 'left' ? -halfW + 0.15 : halfW - 0.15);
      }
      barnGroup.add(fg);
      clickables.push(fg);
      fanBlades.push({ group: blades, on: f.on, speed: (f.speedPct || 100) / 100.0 });
    });

    // 6. Cooling Pads
    (p.pads || []).forEach(function (pd) {
      var mat = new THREE.MeshLambertMaterial({
        color: pd.on ? 0x0ea5e9 : 0x1e3a5f,
        transparent: true,
        opacity: 0.78
      });
      var mesh;
      if (pd.wall === 'front') {
        var len = Math.abs(pd.y1 - pd.y0);
        mesh = new THREE.Mesh(new THREE.BoxGeometry(0.18, pd.h, len), mat);
        mesh.position.set(-halfL + 0.12, pd.h / 2 + 0.2, (pd.y0 + pd.y1) / 2 - halfW);
      } else {
        var lenX = Math.abs(pd.x1 - pd.x0);
        mesh = new THREE.Mesh(new THREE.BoxGeometry(lenX, pd.h, 0.18), mat);
        mesh.position.set((pd.x0 + pd.x1) / 2 - halfL, pd.h / 2 + 0.2, pd.wall === 'left' ? -halfW + 0.12 : halfW - 0.12);
      }
      barnGroup.add(mesh);
      padMeshes.push({ mesh: mesh, on: pd.on });
    });

    // 7. Heaters
    (p.heaters || []).forEach(function (h) {
      var hm = new THREE.Mesh(
        new THREE.CylinderGeometry(0.28, 0.28, 0.7, 12),
        new THREE.MeshStandardMaterial({
          color: h.on ? 0xf97316 : 0x475569,
          emissive: h.on ? 0xea580c : 0x000000,
          emissiveIntensity: h.on ? 0.9 : 0
        })
      );
      hm.rotation.z = Math.PI / 2;
      hm.position.set(h.x - halfL, H * 0.65, h.y - halfW);
      barnGroup.add(hm);
    });

    // 8. Birds (InstancedMesh)
    var bList = (p.birds && p.birds.xy) ? p.birds.xy : [];
    var bCount = Math.min(bList.length / 2, 4000);
    if (bCount > 0) {
      var bSize = (p.birds.size || 0.15) * 0.8;
      var bGeo = new THREE.SphereGeometry(bSize, 6, 5);
      bGeo.scale(1.2, 0.7, 0.9);
      var bMat = new THREE.MeshLambertMaterial({ color: p.birds.color || 0xfacc15 });
      birdMesh = new THREE.InstancedMesh(bGeo, bMat, bCount);
      var dummy = new THREE.Object3D();
      for (var bi = 0; bi < bCount; bi++) {
        dummy.position.set(bList[bi * 2] - halfL, bSize * 0.7, bList[bi * 2 + 1] - halfW);
        dummy.updateMatrix();
        birdMesh.setMatrixAt(bi, dummy.matrix);
      }
      barnGroup.add(birdMesh);
    }

    // 9. Airflow Particles (3000 with 3D arc trajectories)
    var pCount = 3000;
    particlePos = new Float32Array(pCount * 3);
    var pCol = new Float32Array(pCount * 3);
    particleAge = new Float32Array(pCount);
    for (var pi = 0; pi < pCount; pi++) {
      particlePos[pi * 3] = g.x0 + Math.random() * domLen - halfL;
      particlePos[pi * 3 + 1] = 0.25 + Math.random() * Math.max(0.4, H - 0.5);
      particlePos[pi * 3 + 2] = (Math.random() - 0.5) * (W - 0.4);
      particleAge[pi] = Math.random() * 4.0;
      pCol[pi * 3] = 0.22;
      pCol[pi * 3 + 1] = 0.74;
      pCol[pi * 3 + 2] = 0.97;
    }
    var pGeo = new THREE.BufferGeometry();
    pGeo.setAttribute('position', new THREE.BufferAttribute(particlePos, 3));
    pGeo.setAttribute('color', new THREE.BufferAttribute(pCol, 3));
    particlePoints = new THREE.Points(
      pGeo,
      new THREE.PointsMaterial({ size: 0.24, vertexColors: true, transparent: true, opacity: 0.82 })
    );
    barnGroup.add(particlePoints);

    if (!cameraInitialized) {
      cameraInitialized = true;
      camera.position.set(-halfL * 0.75, H * 4.5, halfW * 2.2);
      controls.target.set(0, H * 0.3, 0);
      controls.update();
    }
  }

  function animate() {
    requestAnimationFrame(animate);
    controls.update();

    for (var i = 0; i < fanBlades.length; i++) {
      if (fanBlades[i].on) {
        fanBlades[i].group.rotation.z += 0.22 * (fanBlades[i].speed || 1.0);
      }
    }

    if (particlePoints && currentPayload) {
      var g = currentPayload.grid;
      var L = currentPayload.barn.L, W = currentPayload.barn.W, H = currentPayload.barn.H;
      var halfL = L / 2, halfW = W / 2;
      var domLen = g.nx * g.dx;
      var jet = currentPayload.jet || { dropPointM: W * 0.5, status: 'ideal', tunnel: false };
      var dropM = Math.max(1.0, jet.dropPointM || (W * 0.5));
      var isEarlyDrop = jet.status === 'earlyDrop';

      var pos = particlePoints.geometry.attributes.position.array;
      var count = pos.length / 3;
      for (var k = 0; k < count; k++) {
        var xM = pos[k * 3] + halfL;
        var yH = pos[k * 3 + 1];
        var zM = pos[k * 3 + 2] + halfW;
        var ii = Math.max(0, Math.min(g.nx - 1, Math.floor((xM - g.x0) / g.dx)));
        var jj = Math.max(0, Math.min(g.ny - 1, Math.floor(zM / g.dy)));
        var idx = jj * g.nx + ii;
        var vx = (g.vx[idx] || 0) / 100.0;
        var vy = (g.vy[idx] || 0) / 100.0;

        var vz = 0.0;
        if (!jet.tunnel) {
          var distWall = Math.min(zM, W - zM);
          if (distWall < dropM * 0.55) {
            vz = (H * 0.85 - yH) * 0.06;
          } else if (Math.abs(distWall - dropM) < 1.8) {
            vz = isEarlyDrop ? -0.10 : -0.04;
          } else {
            vz = (H * 0.45 - yH) * 0.02;
          }
        }

        pos[k * 3] += vx * 0.08;
        pos[k * 3 + 1] = Math.max(0.15, Math.min(H + 0.6, yH + vz));
        pos[k * 3 + 2] += vy * 0.08;
        particleAge[k] += 0.016;
        if (particleAge[k] > 4.0 || xM < g.x0 || xM > g.x0 + domLen || zM < 0 || zM > W) {
          pos[k * 3] = g.x0 + Math.random() * domLen - halfL;
          pos[k * 3 + 1] = 0.3 + Math.random() * Math.max(0.4, H - 0.5);
          pos[k * 3 + 2] = (Math.random() - 0.5) * (W - 0.4);
          particleAge[k] = 0;
        }
      }
      particlePoints.geometry.attributes.position.needsUpdate = true;
    }

    renderer.render(scene, camera);
  }
  animate();

  window.addEventListener('resize', function () {
    camera.aspect = wrap.clientWidth / Math.max(1, wrap.clientHeight);
    camera.updateProjectionMatrix();
    renderer.setSize(wrap.clientWidth, Math.max(1, wrap.clientHeight));
  });

  window.dajni = {
    update: function (p) {
      if (p && p.layer) currentLayer = p.layer;
      buildScene(p);
    },
    setLayer: function (name) {
      currentLayer = name;
      if (currentPayload) buildScene(currentPayload);
    },
    setRoof: function (b) {
      showRoof = !!b;
      if (roofMesh) roofMesh.visible = showRoof;
    },
    demo: function () {
      var nx = 40, ny = 12;
      var t = [], te = [], rh = [], sp = [], dead = [], vx = [], vy = [];
      for (var j = 0; j < ny; j++) {
        for (var i = 0; i < nx; i++) {
          t.push(240 + Math.round((i / nx) * 45));
          te.push(230 + Math.round((i / nx) * 40));
          rh.push(550 + Math.round((i / nx) * 100));
          sp.push(15 + Math.round((i / nx) * 15));
          dead.push(i < 4 ? 10 : 0);
          vx.push(180);
          vy.push(j < ny / 2 ? 35 : -35);
        }
      }
      var bxy = [];
      for (var b = 0; b < 600; b++) {
        bxy.push(1 + Math.random() * 58, 0.8 + Math.random() * 10.4);
      }
      buildScene({
        barn: { L: 100, W: 12, H: 3, ridge: 1.2, type: 'closed' },
        brooding: { active: true, x0: 0, x1: 60 },
        jet: { throwM: 5.5, dropPointM: 4.5, status: 'earlyDrop', tunnel: false },
        windows: [
          { id: 0, side: 'left', x0: 10, w: 1.5, h: 0.6, sill: 1.2, open: 50, angleDeg: 30 },
          { id: 1, side: 'right', x0: 10, w: 1.5, h: 0.6, sill: 1.2, open: 50, angleDeg: 30 },
          { id: 2, side: 'left', x0: 40, w: 1.5, h: 0.6, sill: 1.2, open: 50, angleDeg: 30 },
          { id: 3, side: 'right', x0: 40, w: 1.5, h: 0.6, sill: 1.2, open: 50, angleDeg: 30 }
        ],
        fans: [
          { id: 0, wall: 'end', x: 100, y: 3, d: 1.25, on: true, speedPct: 100 },
          { id: 1, wall: 'end', x: 100, y: 6, d: 1.25, on: true, speedPct: 80 },
          { id: 2, wall: 'end', x: 100, y: 9, d: 1.25, on: false, speedPct: 100 }
        ],
        pads: [{ wall: 'front', y0: 1, y1: 11, h: 1.8, on: true }],
        heaters: [{ x: 25, y: 6, on: true }, { x: 45, y: 6, on: true }],
        grid: { nx: nx, ny: ny, x0: 0, dx: 1.5, dy: 1.0, t: t, te: te, rh: rh, speed: sp, dead: dead, vx: vx, vy: vy },
        palette: [
          { v: 20, c: [0.11, 0.31, 0.85] },
          { v: 26, c: [0.13, 0.77, 0.37] },
          { v: 32, c: [0.94, 0.27, 0.27] }
        ],
        birds: { xy: bxy, size: 0.2, color: 0xfacc15 }
      });
    }
  };

  if (typeof DajniChannel !== 'undefined') {
    DajniChannel.postMessage('ready');
  }
})();

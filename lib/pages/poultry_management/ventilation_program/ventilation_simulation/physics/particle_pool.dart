// particle_pool.dart — تجمع جسيمات الهواء (Object Pool) V2
// الفيزياء: الهواء يدخل من الشبابيك → ينتشر لنصف العنبر → يتسحب للشفاطات
// V2: عدد جسيمات ديناميكي + تأثير الشفاطات + تأثير مراوح التقليب + Vortex
import 'dart:math';
import '../models/viz_data.dart';

class ParticlePool {
  static const _maxParticles = 400;
  final List<VizParticle> _pool;
  final Random _rng = Random();

  ParticlePool() : _pool = List.generate(_maxParticles, (_) => VizParticle());

  List<VizParticle> get particles => _pool;
  Iterable<VizParticle> get active => _pool.where((p) => p.active);

  /// حساب الحد الأقصى الفعّال للجسيمات بناءً على الإعدادات
  static int calcActiveLimit(VizConfig config) {
    if (config.windows.every((w) => !w.isRunning || w.openPercent == 0)) return 0;
    final area = config.barnLength * config.barnWidth;
    final speedFactor = config.avgAirSpeed.clamp(0.3, 3.0);
    return (area * speedFactor * 0.5).clamp(80, _maxParticles).toInt();
  }

  /// تحديث الجسيمات كل إطار
  void update(double dt, VizConfig config, List<BarnSection> sections) {
    final speed = config.avgAirSpeed.clamp(0.3, 3.0);
    final windows = config.windows.where((w) => w.isRunning && w.openPercent > 0).toList();
    final activeFans = config.fans.where((f) => f.isRunning).toList();
    final circFans = config.equipment
        .where((e) => e.type == VizEquipType.circulationFan && e.isRunning)
        .toList();

    final activeLimit = calcActiveLimit(config);
    int currentActive = _pool.where((p) => p.active).length;

    for (final p in _pool) {
      if (!p.active) {
        // تفعيل جسيم جديد بنسبة احتمال بناءً على السرعة
        final spawnRate = (speed * 0.08).clamp(0.05, 0.25);
        if (currentActive < activeLimit &&
            _rng.nextDouble() < spawnRate &&
            windows.isNotEmpty) {
          _spawnFromWindow(p, windows, config);
          currentActive++;
        }
        continue;
      }

      // ── فيزياء التدفق ──
      final isFirstHalf = p.y < 0.5;

      if (isFirstHalf) {
        // المرحلة 1: انتشار أفقي من الشبابيك نحو الوسط
        final centerPull = (0.5 - p.x) * 0.025;
        p.vx += centerPull;
        // حركة طولية بطيئة مع بدء جذب من الشفاطات
        p.vy += 0.0008 * speed;
        p.vy = p.vy.clamp(0.005, 0.10);
      } else {
        // المرحلة 2: سحب قوي نحو الشفاطات
        p.vy += 0.006 * speed;
        p.vy = p.vy.clamp(0.02, 0.28);
        // تقارب أفقي نحو أقرب شفاط
        if (activeFans.isNotEmpty) {
          double closestFanX = activeFans
              .map((f) => f.xNorm)
              .reduce((a, b) => (a - p.x).abs() < (b - p.x).abs() ? a : b);
          final pullX = (closestFanX - p.x) * 0.015;
          p.vx += pullX;
        }
        p.vx *= 0.93; // تخميد أفقي في الجزء الثاني
      }

      // ── تأثير مراوح التقليب (دوامة محلية) ──
      for (final cf in circFans) {
        final dx = cf.xNorm - p.x;
        final dy = cf.yNorm - p.y;
        final dist = sqrt(dx * dx + dy * dy);
        if (dist < 0.15 && dist > 0.01) {
          // إضافة حركة دوامة
          final vortexStrength = 0.02 * (1 - dist / 0.15);
          p.vx += -dy / dist * vortexStrength;
          p.vy += dx / dist * vortexStrength * 0.3;
        }
      }

      // ── تذبذب عشوائي طبيعي (Turbulence) ──
      final turbulence = isFirstHalf ? 0.003 : 0.002;
      p.vx += (_rng.nextDouble() - 0.5) * turbulence;
      p.vx = p.vx.clamp(-0.08, 0.08);

      // ── تقدم الجسيم ──
      p.x += p.vx * dt * speed * 1.8;
      p.y += p.vy * dt * speed * 1.8;

      // ── تحديث حرارة الجسيم حسب الشريحة ──
      if (sections.isNotEmpty) {
        final si = (p.y * sections.length).clamp(0, sections.length - 1).toInt();
        // تدريجي: 5% تقارب نحو حرارة الشريحة
        p.temp += (sections[si].temperature - p.temp) * 0.04;
      }

      p.age += dt;

      // ── إنهاء الجسيم ──
      if (p.age > p.maxAge || p.y > 1.02 || p.x < -0.06 || p.x > 1.06) {
        p.active = false;
      }
    }
  }

  /// إنشاء جسيم من شباك عشوائي
  void _spawnFromWindow(VizParticle p, List<VizEquipment> windows, VizConfig config) {
    final win = windows[_rng.nextInt(windows.length)];
    // تشتت صغير في موضع البداية
    p.x = win.xNorm + (_rng.nextDouble() - 0.5) * 0.03;
    p.y = win.yNorm + (_rng.nextDouble() - 0.5) * 0.05;
    p.x = p.x.clamp(0.01, 0.99);
    p.y = p.y.clamp(0.0, 0.5);

    // اتجاه الدخول: من الشبابيك نحو داخل العنبر بزاوية مائلة قليلاً
    final isLeft = win.xNorm < 0.5;
    final openFactor = (win.openPercent / 100).clamp(0.2, 1.0);
    p.vx = isLeft
        ? (0.025 + _rng.nextDouble() * 0.03) * openFactor
        : -(0.025 + _rng.nextDouble() * 0.03) * openFactor;

    // حركة طولية بطيئة مبدئية
    p.vy = 0.004 + _rng.nextDouble() * 0.015;

    p.temp = config.outsideTemp + (_rng.nextDouble() - 0.5) * 1.5;
    p.age = 0;
    p.maxAge = 3.5 + _rng.nextDouble() * 5.5;
    p.size = 1.3 + _rng.nextDouble() * 2.0;
    p.active = true;
  }

  void reset() {
    for (final p in _pool) {
      p.active = false;
    }
  }
}

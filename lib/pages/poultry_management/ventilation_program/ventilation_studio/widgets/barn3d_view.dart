// barn3d_view.dart
// عارض المحاكاة ثلاثية الأبعاد عبر WebView + Three.js مع تفاعل Raycaster للشفاطات والشبابيك

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../engine/barn_layout.dart';
import '../engine/climate_engine.dart';
import '../studio_controller.dart';
import 'barn3d_payload.dart';
import 'palettes.dart';

class Barn3DView extends StatefulWidget {
  final BarnLayout layout;
  final SimulationResult result;
  final StudioLayer layer;
  final double targetTemp;
  final double idealSpeed;
  final int day;
  final bool showBirds;
  final double height;
  final VoidCallback? onFallback2D;
  final void Function(int fanIndex)? onFanTap;
  final void Function(int windowIndex)? onWindowTap;

  const Barn3DView({
    super.key,
    required this.layout,
    required this.result,
    required this.layer,
    required this.targetTemp,
    required this.idealSpeed,
    required this.day,
    required this.showBirds,
    this.height = 280,
    this.onFallback2D,
    this.onFanTap,
    this.onWindowTap,
  });

  static bool get isSupportedPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  @override
  State<Barn3DView> createState() => _Barn3DViewState();
}

class _Barn3DViewState extends State<Barn3DView> {
  WebViewController? _webCtrl;
  bool _ready = false;
  bool _showRoof = true;

  @override
  void initState() {
    super.initState();
    if (Barn3DView.isSupportedPlatform) {
      _initWebView();
    }
  }

  Future<void> _initWebView() async {
    final ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'DajniChannel',
        onMessageReceived: (msg) {
          if (!mounted) return;
          final text = msg.message;
          if (text == 'ready') {
            _ready = true;
            _pushPayload();
          } else if (text.startsWith('fan:')) {
            final idx = int.tryParse(text.substring(4));
            if (idx != null) widget.onFanTap?.call(idx);
          } else if (text.startsWith('window:')) {
            final idx = int.tryParse(text.substring(7));
            if (idx != null) widget.onWindowTap?.call(idx);
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (!mounted) return;
            _ready = true;
            _pushPayload();
          },
        ),
      );

    if (mounted) {
      setState(() => _webCtrl = ctrl);
    }

    final htmlTpl = await rootBundle.loadString('assets/ventilation_3d/barn3d.html');
    final threeJs = await rootBundle.loadString('assets/ventilation_3d/three.min.js');
    final orbitJs = await rootBundle.loadString('assets/ventilation_3d/OrbitControls.js');
    final sceneJs = await rootBundle.loadString('assets/ventilation_3d/barn3d_scene.js');

    final composed = htmlTpl
        .replaceFirst('/*THREE*/', threeJs)
        .replaceFirst('/*ORBIT*/', orbitJs)
        .replaceFirst('/*SCENE*/', sceneJs);

    await ctrl.loadHtmlString(composed);
  }

  @override
  void didUpdateWidget(covariant Barn3DView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_ready &&
        (!identical(oldWidget.result, widget.result) ||
            oldWidget.layer != widget.layer ||
            oldWidget.showBirds != widget.showBirds)) {
      _pushPayload();
    }
  }

  void _pushPayload() {
    final ctrl = _webCtrl;
    if (ctrl == null || !_ready) return;
    final payload = Barn3DPayload.build(
      layout: widget.layout,
      result: widget.result,
      layer: widget.layer,
      targetTemp: widget.targetTemp,
      idealSpeed: widget.idealSpeed,
      day: widget.day,
      showBirds: widget.showBirds,
    );
    ctrl.runJavaScript('window.dajni.update(${jsonEncode(payload)});');
  }

  void _toggleRoof() {
    setState(() => _showRoof = !_showRoof);
    if (_ready && _webCtrl != null) {
      _webCtrl!.runJavaScript('window.dajni.setRoof($_showRoof);');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Barn3DView.isSupportedPlatform) {
      return Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: StudioColors.bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: StudioColors.border),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.view_in_ar_rounded, color: StudioColors.dimText, size: 36),
              const SizedBox(height: 8),
              const Text(
                'العرض ثلاثي الأبعاد غير مدعوم على هذا الجهاز',
                style: TextStyle(color: StudioColors.brightText, fontSize: 13),
              ),
              if (widget.onFallback2D != null) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: widget.onFallback2D,
                  child: const Text('العودة للمسقط الأفقي'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            if (_webCtrl != null)
              WebViewWidget(
                controller: _webCtrl!,
                gestureRecognizers: {
                  Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                },
              )
            else
              const Center(child: CircularProgressIndicator()),

            Positioned(
              top: 8,
              left: 8,
              child: Row(
                children: [
                  _chipBtn(
                    _showRoof ? 'إخفاء السقف' : 'إظهار السقف',
                    Icons.roofing_rounded,
                    _toggleRoof,
                  ),
                  const SizedBox(width: 6),
                  _chipBtn(
                    'ملء الشاشة',
                    Icons.fullscreen_rounded,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          backgroundColor: StudioColors.bg,
                          appBar: AppBar(
                            backgroundColor: StudioColors.surface,
                            title: const Text('عرض ثلاثي الأبعاد', style: TextStyle(fontSize: 15)),
                          ),
                          body: Barn3DView(
                            layout: widget.layout,
                            result: widget.result,
                            layer: widget.layer,
                            targetTemp: widget.targetTemp,
                            idealSpeed: widget.idealSpeed,
                            day: widget.day,
                            showBirds: widget.showBirds,
                            onFanTap: widget.onFanTap,
                            onWindowTap: widget.onWindowTap,
                            height: MediaQuery.sizeOf(context).height,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chipBtn(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: StudioColors.surface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: StudioColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: StudioColors.accent),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: StudioColors.brightText, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

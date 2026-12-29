import 'dart:async' show unawaited;
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../data/local_anatomy_asset_server.dart';
import '../domain/anatomy_models.dart';

/// Metadata for a structure tapped or searched in the offline 3D Écorché Atlas.
class AtlasStructureInfo {
  const AtlasStructureInfo({
    required this.name,
    required this.layer,
    required this.tissue,
    required this.side,
    this.fma = '',
    this.source = '',
  });

  final String name;
  final String layer;
  final String tissue;
  final String side;
  final String fma;
  final String source;
}

/// Lightweight searchable index entry returned once the offline GLB loads.
class AtlasCatalogEntry {
  const AtlasCatalogEntry({
    required this.name,
    required this.layer,
    required this.side,
  });

  final String name;
  final String layer;
  final String side;
}

/// Returns true when the current platform provides a real native WebView
/// (Android / iOS). Returns false in headless Flutter widget tests so tests
/// cleanly fall back to the procedural [Anatomy3dPainter] canvas.
bool get isNativeAtlasWebViewSupported => WebViewPlatform.instance != null;

/// Interactive 100% offline 3D Human Anatomy Atlas (`Charleeh/ecorche` 634
/// individual meshes + P&O Clinical Ligaments & Tendons layer) hosted on a
/// device-local `127.0.0.1` loopback HTTP server inside `WebViewWidget`.
class Ecorche3dAtlasView extends StatefulWidget {
  const Ecorche3dAtlasView({
    super.key,
    required this.isDark,
    required this.regionId,
    required this.showBones,
    required this.showCartilage,
    required this.showSuperficialMuscles,
    required this.showDeepMuscles,
    required this.showLigaments,
    required this.sideFilter,
    required this.muscleOpacity,
    required this.showPlane,
    required this.planeY,
    this.onReady,
    this.onStructureSelected,
    this.onCountsChanged,
    this.onError,
  });

  final bool isDark;
  final AnatomyModelId regionId;
  final bool showBones;
  final bool showCartilage;
  final bool showSuperficialMuscles;
  final bool showDeepMuscles;
  final bool showLigaments;
  final String sideFilter;
  final double muscleOpacity;
  final bool showPlane;
  final double planeY;
  final ValueChanged<List<AtlasCatalogEntry>>? onReady;
  final ValueChanged<AtlasStructureInfo?>? onStructureSelected;
  final void Function({
    required int visible,
    required int total,
    required int hiddenCount,
    required String? isolated,
  })?
  onCountsChanged;
  final ValueChanged<String>? onError;

  @override
  State<Ecorche3dAtlasView> createState() => Ecorche3dAtlasViewState();
}

class Ecorche3dAtlasViewState extends State<Ecorche3dAtlasView> {
  WebViewController? _controller;
  bool _ready = false;
  String? _bootError;

  @override
  void initState() {
    super.initState();
    unawaited(_initWebView());
  }

  Future<void> _initWebView() async {
    try {
      final Uri url = await LocalAnatomyAssetServer.instance.ensureStarted();
      if (!mounted) return;

      final WebViewController ctrl = WebViewController();
      await ctrl.setJavaScriptMode(JavaScriptMode.unrestricted);
      await ctrl.setBackgroundColor(
        widget.isDark ? const Color(0xFF0D151C) : const Color(0xFFF4F7FA),
      );
      await ctrl.addJavaScriptChannel(
        'AnatomyBridge',
        onMessageReceived: _handleJsMessage,
      );
      await ctrl.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest req) {
            // Strictly allow only device-local loopback requests
            final Uri? parsed = Uri.tryParse(req.url);
            if (parsed != null && parsed.host == '127.0.0.1') {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      );

      await ctrl.loadRequest(url);
      if (mounted) {
        setState(() => _controller = ctrl);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _bootError = e.toString());
        widget.onError?.call(e.toString());
      }
    }
  }

  void _handleJsMessage(JavaScriptMessage msg) {
    try {
      final Object? decoded = jsonDecode(msg.message);
      if (decoded is! Map<String, Object?>) return;
      final String type = (decoded['type'] as String?) ?? '';
      switch (type) {
        case 'ready':
          _ready = true;
          _syncAllStateToJs();
          final List<Object?> rawCatalog =
              (decoded['catalog'] as List<Object?>?) ?? const <Object?>[];
          final List<AtlasCatalogEntry> entries =
              rawCatalog.whereType<Map<String, Object?>>().map((e) {
                return AtlasCatalogEntry(
                  name: (e['name'] as String?) ?? '',
                  layer: (e['layer'] as String?) ?? 'bones',
                  side: (e['side'] as String?) ?? 'midline',
                );
              }).toList();
          widget.onReady?.call(entries);
        case 'selected':
          final String? name = decoded['name'] as String?;
          if (name == null || name.isEmpty) {
            widget.onStructureSelected?.call(null);
          } else {
            widget.onStructureSelected?.call(
              AtlasStructureInfo(
                name: name,
                layer: (decoded['layer'] as String?) ?? '',
                tissue: (decoded['tissue'] as String?) ?? '',
                side: (decoded['side'] as String?) ?? 'midline',
                fma: (decoded['fma'] as String?) ?? '',
                source: (decoded['source'] as String?) ?? '',
              ),
            );
          }
        case 'counts':
          widget.onCountsChanged?.call(
            visible: (decoded['visible'] as num?)?.toInt() ?? 0,
            total: (decoded['total'] as num?)?.toInt() ?? 0,
            hiddenCount: (decoded['hiddenCount'] as num?)?.toInt() ?? 0,
            isolated: decoded['isolated'] as String?,
          );
        case 'error':
          final String err = (decoded['message'] as String?) ?? 'Unknown error';
          if (mounted) setState(() => _bootError = err);
          widget.onError?.call(err);
      }
    } catch (_) {
      // Ignore malformed bridge payloads
    }
  }

  void _runJs(String script) {
    final WebViewController? ctrl = _controller;
    if (ctrl == null || !_ready) return;
    unawaited(ctrl.runJavaScript(script).catchError((_) {}));
  }

  void _syncAllStateToJs() {
    _runJs(
      'window.poAtlas && ('
      'window.poAtlas.setTheme(${widget.isDark}),'
      'window.poAtlas.setLayerVisible("bones", ${widget.showBones}),'
      'window.poAtlas.setLayerVisible("cartilage", ${widget.showCartilage}),'
      'window.poAtlas.setLayerVisible("superficial", ${widget.showSuperficialMuscles}),'
      'window.poAtlas.setLayerVisible("deep", ${widget.showDeepMuscles}),'
      'window.poAtlas.setLayerVisible("ligaments", ${widget.showLigaments}),'
      'window.poAtlas.setSideFilter(${jsonEncode(widget.sideFilter)}),'
      'window.poAtlas.setMuscleOpacity(${widget.muscleOpacity.toStringAsFixed(2)}),'
      'window.poAtlas.setPlane(${widget.showPlane}, ${widget.planeY.toStringAsFixed(3)}),'
      'window.poAtlas.focusRegion(${jsonEncode(widget.regionId.value)})'
      ');',
    );
  }

  @override
  void didUpdateWidget(covariant Ecorche3dAtlasView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_ready) return;
    if (oldWidget.isDark != widget.isDark) {
      _runJs('window.poAtlas?.setTheme(${widget.isDark});');
    }
    if (oldWidget.showBones != widget.showBones) {
      _runJs('window.poAtlas?.setLayerVisible("bones", ${widget.showBones});');
    }
    if (oldWidget.showCartilage != widget.showCartilage) {
      _runJs(
        'window.poAtlas?.setLayerVisible("cartilage", ${widget.showCartilage});',
      );
    }
    if (oldWidget.showSuperficialMuscles != widget.showSuperficialMuscles) {
      _runJs(
        'window.poAtlas?.setLayerVisible("superficial", ${widget.showSuperficialMuscles});',
      );
    }
    if (oldWidget.showDeepMuscles != widget.showDeepMuscles) {
      _runJs(
        'window.poAtlas?.setLayerVisible("deep", ${widget.showDeepMuscles});',
      );
    }
    if (oldWidget.showLigaments != widget.showLigaments) {
      _runJs(
        'window.poAtlas?.setLayerVisible("ligaments", ${widget.showLigaments});',
      );
    }
    if (oldWidget.sideFilter != widget.sideFilter) {
      _runJs(
        'window.poAtlas?.setSideFilter(${jsonEncode(widget.sideFilter)});',
      );
    }
    if ((oldWidget.muscleOpacity - widget.muscleOpacity).abs() > 0.005) {
      _runJs(
        'window.poAtlas?.setMuscleOpacity(${widget.muscleOpacity.toStringAsFixed(2)});',
      );
    }
    if (oldWidget.regionId != widget.regionId) {
      _runJs(
        'window.poAtlas?.focusRegion(${jsonEncode(widget.regionId.value)});',
      );
    }
    if (oldWidget.showPlane != widget.showPlane ||
        (oldWidget.planeY - widget.planeY).abs() > 0.005) {
      _runJs(
        'window.poAtlas?.setPlane(${widget.showPlane}, ${widget.planeY.toStringAsFixed(3)});',
      );
    }
  }

  /// Imperative controls invoked from parent toolbar buttons.
  void setCameraPreset(AnatomyCameraPreset preset) {
    final String key = switch (preset) {
      AnatomyCameraPreset.anterior => 'anterior',
      AnatomyCameraPreset.posterior => 'posterior',
      AnatomyCameraPreset.medial => 'medial',
      AnatomyCameraPreset.lateral => 'lateral',
      AnatomyCameraPreset.transverse => 'transverse',
      AnatomyCameraPreset.reset => 'anterior',
    };
    _runJs('window.poAtlas?.setCameraPreset(${jsonEncode(key)});');
  }

  void zoomIn() => _runJs('window.poAtlas?.zoomStep(0.82);');

  void zoomOut() => _runJs('window.poAtlas?.zoomStep(1.22);');

  void hideSelected() => _runJs('window.poAtlas?.hideSelected();');

  void isolateSelected() => _runJs('window.poAtlas?.isolateSelected();');

  void showAll() => _runJs('window.poAtlas?.showAll();');

  void selectStructureByName(String name) =>
      _runJs('window.poAtlas?.selectByName(${jsonEncode(name)});');

  @override
  Widget build(BuildContext context) {
    if (_bootError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '3D Atlas could not initialize: $_bootError',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final WebViewController? ctrl = _controller;
    if (ctrl == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return WebViewWidget(
      key: const ValueKey<String>('ecorche_3d_webview'),
      controller: ctrl,
    );
  }
}

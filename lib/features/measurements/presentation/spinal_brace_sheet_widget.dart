import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/clinical_constants.dart';
import '../../../core/utilities/unit_converter.dart';
import '../../../core/widgets/clinical_card.dart';
import '../../../shared/themes/app_colors.dart';
import '../../../shared/themes/app_typography.dart';
import '../domain/anatomical_diagram_models.dart';
import 'anatomical_diagram_painter.dart';
import 'interactive_measurement_diagrams.dart';

/// Anterior level spec for the Spinal Brace Measurement Sheet:
/// Circle (○) = Circumference, Triangle (△) = Width.
class SpinalAnteriorLevelSpec {
  const SpinalAnteriorLevelSpec({
    required this.key,
    required this.label,
    required this.yFraction,
    required this.halfWidthFraction,
  });

  final String key;
  final String label;
  final double yFraction;
  final double halfWidthFraction;

  String get circMeasurementName => 'Spinal $label Circumference';
  String get widthMeasurementName => 'Spinal $label Width';
}

/// Lateral height spec for the Spinal Brace Measurement Sheet:
/// Square (□) = Vertical Height referenced to Waist.
class SpinalHeightSpec {
  const SpinalHeightSpec({
    required this.key,
    required this.label,
    required this.isPosterior,
    required this.yStartFrac,
    required this.yEndFrac,
    required this.lane,
  });

  final String key;
  final String label;
  final bool isPosterior;
  final double yStartFrac;
  final double yEndFrac;
  final int lane; // 0 = inner track, 1 = outer track

  String get measurementName => 'Spinal Height: $label';
}

/// Exact vendor-neutral Custom Spinal Brace Measurement Sheet matching clinical
/// spinal orthosis order forms:
/// - Key: Circle (○) Circumference | Triangle (△) Width | Square (□) Height
/// - Lordosis selector: 0° / 15°
/// - Left: Anterior Coronal Torso with ALL 24 articulated vertebrae (C7, T1–T12,
///   L1–L5, Sacrum/Coccyx) + 7 horizontal ○/△ measurement levels
/// - Right: Lateral Sagittal Profile with full S-curve vertebral column,
///   scapula, pelvis/ASIS/pubis/trochanter, gluteal fold + 11 □ height tracks
class SpinalBraceSheetWidget extends StatefulWidget {
  const SpinalBraceSheetWidget({
    super.key,
    required this.unit,
    required this.valuesByKey,
    required this.onValueChanged,
    this.readOnly = false,
    this.showScoliosisExtras = true,
  });

  final String unit;
  final Map<String, double> valuesByKey;
  final DiagramValueChanged onValueChanged;
  final bool readOnly;
  final bool showScoliosisExtras;

  static const List<SpinalAnteriorLevelSpec> anteriorLevels =
      <SpinalAnteriorLevelSpec>[
        SpinalAnteriorLevelSpec(
          key: 'axilla',
          label: 'Axilla',
          yFraction: 0.22,
          halfWidthFraction: 0.34,
        ),
        SpinalAnteriorLevelSpec(
          key: 'nipple',
          label: 'Nipple Line',
          yFraction: 0.32,
          halfWidthFraction: 0.32,
        ),
        SpinalAnteriorLevelSpec(
          key: 'xiphoid',
          label: 'Xiphoid',
          yFraction: 0.43,
          halfWidthFraction: 0.29,
        ),
        SpinalAnteriorLevelSpec(
          key: 'lower_rib',
          label: 'L. Rib',
          yFraction: 0.51,
          halfWidthFraction: 0.27,
        ),
        SpinalAnteriorLevelSpec(
          key: 'waist',
          label: 'Waist',
          yFraction: 0.61,
          halfWidthFraction: 0.25,
        ),
        SpinalAnteriorLevelSpec(
          key: 'asis',
          label: 'A.S.I.S.',
          yFraction: 0.77,
          halfWidthFraction: 0.31,
        ),
        SpinalAnteriorLevelSpec(
          key: 'trochanter',
          label: 'Trochanter',
          yFraction: 0.89,
          halfWidthFraction: 0.33,
        ),
      ];

  static const List<SpinalHeightSpec> heightSpecs = <SpinalHeightSpec>[
    // Posterior heights (left side of lateral profile)
    SpinalHeightSpec(
      key: 'sup_scapula',
      label: 'Sup. Scapula to Waist',
      isPosterior: true,
      yStartFrac: 0.22,
      yEndFrac: 0.61,
      lane: 1,
    ),
    SpinalHeightSpec(
      key: 'inf_scapula',
      label: 'Inf. Scapula to Waist',
      isPosterior: true,
      yStartFrac: 0.36,
      yEndFrac: 0.61,
      lane: 0,
    ),
    SpinalHeightSpec(
      key: 'coccyx',
      label: 'Waist to Coccyx',
      isPosterior: true,
      yStartFrac: 0.61,
      yEndFrac: 0.83,
      lane: 0,
    ),
    SpinalHeightSpec(
      key: 'gluteal',
      label: 'Waist to Gluteal Fold',
      isPosterior: true,
      yStartFrac: 0.61,
      yEndFrac: 0.90,
      lane: 1,
    ),
    // Anterior heights (right side of lateral profile)
    SpinalHeightSpec(
      key: 'sternal',
      label: 'Sternal Notch to Waist',
      isPosterior: false,
      yStartFrac: 0.16,
      yEndFrac: 0.61,
      lane: 1,
    ),
    SpinalHeightSpec(
      key: 'axilla_ht',
      label: 'Axilla to Waist',
      isPosterior: false,
      yStartFrac: 0.26,
      yEndFrac: 0.61,
      lane: 0,
    ),
    SpinalHeightSpec(
      key: 'nipple_ht',
      label: 'Nipple Line to Waist',
      isPosterior: false,
      yStartFrac: 0.34,
      yEndFrac: 0.61,
      lane: 0,
    ),
    SpinalHeightSpec(
      key: 'xiphoid_ht',
      label: 'Xiphoid to Waist',
      isPosterior: false,
      yStartFrac: 0.44,
      yEndFrac: 0.61,
      lane: 0,
    ),
    SpinalHeightSpec(
      key: 'asis_ht',
      label: 'Waist to A.S.I.S.',
      isPosterior: false,
      yStartFrac: 0.61,
      yEndFrac: 0.76,
      lane: 0,
    ),
    SpinalHeightSpec(
      key: 'pubis_ht',
      label: 'Waist to Pubis',
      isPosterior: false,
      yStartFrac: 0.61,
      yEndFrac: 0.84,
      lane: 1,
    ),
    SpinalHeightSpec(
      key: 'troch_ht',
      label: 'Waist to Trochanter',
      isPosterior: false,
      yStartFrac: 0.61,
      yEndFrac: 0.90,
      lane: 1,
    ),
  ];

  static const String lordosisMeasurementName = 'Spinal Lordosis (°)';

  @override
  State<SpinalBraceSheetWidget> createState() => _SpinalBraceSheetWidgetState();
}

class _SpinalBraceSheetWidgetState extends State<SpinalBraceSheetWidget> {
  final Map<String, TextEditingController> _ctrls =
      <String, TextEditingController>{};
  String? _activeKey;
  bool _showTransverse = false;
  TransverseSpinalLevel _activeTransverseLevel = TransverseSpinalLevel.waist;

  @override
  void dispose() {
    for (final TextEditingController c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SpinalBraceSheetWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.unit != widget.unit ||
        oldWidget.valuesByKey != widget.valuesByKey) {
      _syncControllers();
    }
  }

  String _key(String name) => 'midline::$name';

  TextEditingController _ctrlFor(String name, {bool rawUnit = false}) {
    final String k = _key(name);
    return _ctrls.putIfAbsent(k, () {
      final double? v = widget.valuesByKey[k];
      if (v == null) return TextEditingController();
      return TextEditingController(
        text: UnitConverter.formatValue(
          rawUnit
              ? v
              : UnitConverter.convert(
                value: v,
                fromUnit: 'mm',
                toUnit: widget.unit,
              ),
        ),
      );
    });
  }

  void _syncControllers() {
    for (final MapEntry<String, TextEditingController> e in _ctrls.entries) {
      final bool isRaw = e.key.contains('(°)') || e.key.contains('(0-5)');
      final double? v = widget.valuesByKey[e.key];
      final String desired =
          v == null
              ? ''
              : UnitConverter.formatValue(
                isRaw
                    ? v
                    : UnitConverter.convert(
                      value: v,
                      fromUnit: 'mm',
                      toUnit: widget.unit,
                    ),
              );
      if (e.value.text != desired) {
        e.value.text = desired;
      }
    }
  }

  void _emit(
    String name,
    MeasurementType type,
    MeasurementMethod method,
    String raw, {
    String? unitOverride,
  }) {
    final String cleaned = raw.trim();
    widget.onValueChanged(
      measurementName: name,
      measurementType: type,
      measurementMethod: method,
      side: 'midline',
      unit: unitOverride ?? widget.unit,
      numericValue: cleaned.isEmpty ? null : double.tryParse(cleaned),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final double? lordosis =
        widget.valuesByKey[_key(
          SpinalBraceSheetWidget.lordosisMeasurementName,
        )];
    final double? cobb =
        widget.valuesByKey[_key(DiagramFamily.scoliosisMetrics.first.label)];

    final Set<String> filledKeys = <String>{
      for (final SpinalAnteriorLevelSpec lvl
          in SpinalBraceSheetWidget.anteriorLevels) ...<String>[
        if (widget.valuesByKey.containsKey(_key(lvl.circMeasurementName)))
          'circ_${lvl.key}',
        if (widget.valuesByKey.containsKey(_key(lvl.widthMeasurementName)))
          'width_${lvl.key}',
      ],
      for (final SpinalHeightSpec h in SpinalBraceSheetWidget.heightSpecs)
        if (widget.valuesByKey.containsKey(_key(h.measurementName)))
          'ht_${h.key}',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ClinicalCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Custom Spinal Brace Measurement Sheet',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Full vertebral column (C7–T12–L5–Sacrum) • All values saved in mm (${widget.unit})',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  // Lordosis 0° / 15° selector matching reference sheet
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'Lordosis:',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('0°'),
                        selected: lordosis == 0.0,
                        onSelected:
                            widget.readOnly
                                ? null
                                : (_) => _emit(
                                  SpinalBraceSheetWidget
                                      .lordosisMeasurementName,
                                  MeasurementType.angle,
                                  MeasurementMethod.goniometer,
                                  '0',
                                  unitOverride: 'deg',
                                ),
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: const Text('15°'),
                        selected: lordosis == 15.0,
                        onSelected:
                            widget.readOnly
                                ? null
                                : (_) => _emit(
                                  SpinalBraceSheetWidget
                                      .lordosisMeasurementName,
                                  MeasurementType.angle,
                                  MeasurementMethod.goniometer,
                                  '15',
                                  unitOverride: 'deg',
                                ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Geometric measurement symbol key: ○ Circumference | △ Width | □ Height
              _SpinalSymbolKeyBar(isDark: isDark),
              const SizedBox(height: 12),

              // Dual Anterior (Coronal + All Vertebrae) & Lateral (Sagittal + All Vertebrae) Sheet
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  final bool wide = c.maxWidth >= 600;
                  final double canvasHeight = wide ? 340 : 620;
                  return RepaintBoundary(
                    child: SizedBox(
                      width: double.infinity,
                      height: canvasHeight,
                      child: CustomPaint(
                        key: const ValueKey<String>(
                          'spinal_brace_sheet_canvas',
                        ),
                        size: Size(c.maxWidth, canvasHeight),
                        painter: SpinalBraceSheetPainter(
                          isDark: isDark,
                          sideBySide: wide,
                          activeKey: _activeKey,
                          filledKeys: filledKeys,
                          primaryCobbDeg: cobb,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 24),

              // Section A: ○ Circumference & △ Width table across all 7 anatomical levels
              Text(
                '○ Circumference & △ Width (Anterior Coronal Levels • ${widget.unit})',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ...SpinalBraceSheetWidget.anteriorLevels.map((
                SpinalAnteriorLevelSpec lvl,
              ) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 96,
                        child: Text(
                          lvl.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Focus(
                          onFocusChange:
                              (bool f) => setState(
                                () => _activeKey = f ? 'circ_${lvl.key}' : null,
                              ),
                          child: TextField(
                            key: ValueKey<String>('spinal_circ_${lvl.key}'),
                            controller: _ctrlFor(lvl.circMeasurementName),
                            readOnly: widget.readOnly,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontFeatures: AppTypography.tabularFigures,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: '○ Circ (${widget.unit})',
                            ),
                            onChanged:
                                (String v) => _emit(
                                  lvl.circMeasurementName,
                                  MeasurementType.circumference,
                                  MeasurementMethod.measuringTape,
                                  v,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Focus(
                          onFocusChange:
                              (bool f) => setState(
                                () =>
                                    _activeKey = f ? 'width_${lvl.key}' : null,
                              ),
                          child: TextField(
                            key: ValueKey<String>('spinal_width_${lvl.key}'),
                            controller: _ctrlFor(lvl.widthMeasurementName),
                            readOnly: widget.readOnly,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontFeatures: AppTypography.tabularFigures,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: '△ Width (${widget.unit})',
                            ),
                            onChanged:
                                (String v) => _emit(
                                  lvl.widthMeasurementName,
                                  MeasurementType.mlDiameter,
                                  MeasurementMethod.anthropometer,
                                  v,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(height: 24),

              // Section B: □ Heights (Lateral Profile — Posterior & Anterior to Waist)
              Text(
                '□ Anterior & Posterior Heights (Lateral Profile • ${widget.unit})',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children:
                    SpinalBraceSheetWidget.heightSpecs.map((
                      SpinalHeightSpec h,
                    ) {
                      return SizedBox(
                        width: 170,
                        child: Focus(
                          onFocusChange:
                              (bool f) => setState(
                                () => _activeKey = f ? 'ht_${h.key}' : null,
                              ),
                          child: TextField(
                            key: ValueKey<String>('spinal_ht_${h.key}'),
                            controller: _ctrlFor(h.measurementName),
                            readOnly: widget.readOnly,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontFeatures: AppTypography.tabularFigures,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: '□ ${h.label}',
                              suffixText: widget.unit,
                            ),
                            onChanged:
                                (String v) => _emit(
                                  h.measurementName,
                                  MeasurementType.landmarkToLandmark,
                                  MeasurementMethod.measuringTape,
                                  v,
                                ),
                          ),
                        ),
                      );
                    }).toList(),
              ),

              if (widget.showScoliosisExtras) ...<Widget>[
                const Divider(height: 24),
                Text(
                  'Scoliosis clinical parameters (Cobb, ATR, Risser)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children:
                      DiagramFamily.scoliosisMetrics.map((
                        ScoliosisMetricSpec m,
                      ) {
                        final String unitText =
                            m.isAngle
                                ? 'deg'
                                : (m.unit == 'score' ? 'score' : widget.unit);
                        final String? override =
                            m.isAngle
                                ? 'deg'
                                : (m.unit == 'score' ? 'score' : null);
                        return SizedBox(
                          width: 162,
                          child: TextField(
                            key: ValueKey<String>('scol_pill_${m.code}'),
                            controller: _ctrlFor(
                              m.label,
                              rawUnit: override != null,
                            ),
                            readOnly: widget.readOnly,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontFeatures: AppTypography.tabularFigures,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: m.label,
                              suffixText: unitText,
                            ),
                            onChanged:
                                (String v) => _emit(
                                  m.label,
                                  m.type,
                                  m.method,
                                  v,
                                  unitOverride: override,
                                ),
                          ),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed:
                        () =>
                            setState(() => _showTransverse = !_showTransverse),
                    icon: Icon(
                      _showTransverse
                          ? Icons.expand_less_rounded
                          : Icons.donut_large_outlined,
                      size: 18,
                    ),
                    label: Text(
                      _showTransverse
                          ? 'Hide optional axial (transverse) cross-section'
                          : 'Show optional axial (transverse) cross-section',
                    ),
                  ),
                ),
                if (_showTransverse) ...<Widget>[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children:
                        TransverseSpinalLevel.values
                            .map(
                              (TransverseSpinalLevel lvl) => ChoiceChip(
                                label: Text(lvl.label),
                                selected: _activeTransverseLevel == lvl,
                                onSelected:
                                    (_) => setState(
                                      () => _activeTransverseLevel = lvl,
                                    ),
                              ),
                            )
                            .toList(),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 180,
                    child: CustomPaint(
                      painter: TransverseSpinalDiagramPainter(
                        level: _activeTransverseLevel,
                        isDark: isDark,
                        activeMetric: null,
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SpinalSymbolKeyBar extends StatelessWidget {
  const _SpinalSymbolKeyBar({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color guide =
        isDark
            ? AppColors.warningFor(Brightness.dark)
            : const Color(0xFFD97706);
    final TextStyle? st = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700);
    return Wrap(
      spacing: 18,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.circle_outlined, size: 16, color: guide),
            const SizedBox(width: 5),
            Text('Circumference', style: st),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.change_history_rounded, size: 16, color: guide),
            const SizedBox(width: 5),
            Text('Width', style: st),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.crop_square_rounded, size: 16, color: guide),
            const SizedBox(width: 5),
            Text('Height', style: st),
          ],
        ),
      ],
    );
  }
}

/// Technical Anterior Coronal + Lateral Sagittal Spinal Brace Measurement Sheet
/// painter with **all 24 individual articulated vertebrae** (`C7`, `T1–T12`,
/// `L1–L5`, `Sacrum`, `Coccyx`) plus Circle (`○`), Triangle (`△`), and Square (`□`)
/// callouts matching clinical spinal orthosis order forms.
class SpinalBraceSheetPainter extends CustomPainter {
  const SpinalBraceSheetPainter({
    required this.isDark,
    required this.sideBySide,
    this.activeKey,
    this.filledKeys = const <String>{},
    this.primaryCobbDeg,
  });

  final bool isDark;
  final bool sideBySide;
  final String? activeKey;
  final Set<String> filledKeys;
  final double? primaryCobbDeg;

  Color get _ink => isDark ? const Color(0xFFE2E8F0) : const Color(0xFF0F172A);
  Color get _guide =>
      isDark ? AppColors.warningFor(Brightness.dark) : const Color(0xFFD97706);
  Color get _accent => isDark ? AppColors.primaryDark : AppColors.primaryLight;
  Color get _vertebraFill =>
      isDark
          ? const Color(0xFFE5DAC4).withValues(alpha: 0.28)
          : const Color(0xFFF3EBDC);
  Color get _vertebraStroke =>
      isDark ? const Color(0xFFD6CBB8) : const Color(0xFF6B5E4C);

  @override
  void paint(Canvas canvas, Size size) {
    if (sideBySide) {
      final Rect leftRect = Rect.fromLTWH(0, 0, size.width * 0.49, size.height);
      final Rect rightRect = Rect.fromLTWH(
        size.width * 0.51,
        0,
        size.width * 0.49,
        size.height,
      );
      _paintAnteriorCoronal(canvas, leftRect);
      _paintLateralSagittal(canvas, rightRect);
    } else {
      final Rect topRect = Rect.fromLTWH(0, 0, size.width, size.height * 0.48);
      final Rect botRect = Rect.fromLTWH(
        0,
        size.height * 0.52,
        size.width,
        size.height * 0.48,
      );
      _paintAnteriorCoronal(canvas, topRect);
      _paintLateralSagittal(canvas, botRect);
    }
  }

  void _paintAnteriorCoronal(Canvas canvas, Rect rect) {
    final double cx = rect.center.dx;
    final double w = rect.width;
    final double h = rect.height;
    final double top = rect.top;

    final Paint bodyLine =
        Paint()
          ..color = _ink
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;

    // 1. Clean anterior torso outline (collarbones, pectoral/axilla, costal arch, waist, iliac crests, pelvis/trochanters)
    final double shW = w * 0.25;
    final double waistW = w * 0.175;
    final double hipW = w * 0.235;
    final Path torso =
        Path()
          // Left lateral silhouette
          ..moveTo(cx - shW * 1.15, top + h * 0.23)
          ..quadraticBezierTo(
            cx - shW * 0.92,
            top + h * 0.42,
            cx - waistW,
            top + h * 0.60,
          )
          ..quadraticBezierTo(
            cx - hipW * 1.05,
            top + h * 0.77,
            cx - hipW * 0.98,
            top + h * 0.95,
          )
          // Right lateral silhouette
          ..moveTo(cx + shW * 1.15, top + h * 0.23)
          ..quadraticBezierTo(
            cx + shW * 0.92,
            top + h * 0.42,
            cx + waistW,
            top + h * 0.60,
          )
          ..quadraticBezierTo(
            cx + hipW * 1.05,
            top + h * 0.77,
            cx + hipW * 0.98,
            top + h * 0.95,
          );
    canvas.drawPath(torso, bodyLine);

    // Collarbone / neck V-notch
    canvas.drawPath(
      Path()
        ..moveTo(cx - shW * 1.1, top + h * 0.15)
        ..quadraticBezierTo(
          cx - shW * 0.7,
          top + h * 0.12,
          cx - 16,
          top + h * 0.08,
        )
        ..moveTo(cx + shW * 1.1, top + h * 0.15)
        ..quadraticBezierTo(
          cx + shW * 0.7,
          top + h * 0.12,
          cx + 16,
          top + h * 0.08,
        )
        ..moveTo(cx - 10, top + h * 0.10)
        ..lineTo(cx, top + h * 0.15)
        ..lineTo(cx + 10, top + h * 0.10),
      bodyLine,
    );

    // Costal arch (lower ribs) & pelvic rim cues
    canvas.drawPath(
      Path()
        ..moveTo(cx - waistW * 0.96, top + h * 0.56)
        ..quadraticBezierTo(
          cx - waistW * 0.45,
          top + h * 0.41,
          cx,
          top + h * 0.41,
        )
        ..quadraticBezierTo(
          cx + waistW * 0.45,
          top + h * 0.41,
          cx + waistW * 0.96,
          top + h * 0.56,
        ),
      bodyLine,
    );
    // Pubic symphysis arch
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, top + h * 0.90),
        width: w * 0.14,
        height: h * 0.08,
      ),
      0.15,
      math.pi - 0.30,
      false,
      bodyLine,
    );

    // 2. ALL 24 articulated individual vertebrae down the coronal midline (C7, T1-T12, L1-L5, Sacrum/Coccyx)
    final double cobb = (primaryCobbDeg ?? 0).clamp(0.0, 55.0);
    final double curveAmp = cobb == 0 ? 0.0 : 4.0 + (cobb / 55.0) * 14.0;
    const List<String> vertLabels = <String>[
      'C7',
      'T1',
      'T2',
      'T3',
      'T4',
      'T5',
      'T6',
      'T7',
      'T8',
      'T9',
      'T10',
      'T11',
      'T12',
      'L1',
      'L2',
      'L3',
      'L4',
      'L5',
      'S1',
      'S2',
      'S3',
      'S4',
      'S5',
      'Cx',
    ];
    final double spineTop = top + h * 0.16;
    final double spineBot = top + h * 0.89;
    final double stepY = (spineBot - spineTop) / vertLabels.length;

    final Paint vFill = Paint()..color = _vertebraFill;
    final Paint vStroke =
        Paint()
          ..color = _vertebraStroke
          ..strokeWidth = 0.95
          ..style = PaintingStyle.stroke;

    for (int i = 0; i < vertLabels.length; i++) {
      final double t = i / (vertLabels.length - 1);
      final double vy = spineTop + i * stepY;
      // Optional scoliosis lateral deviation in thoracic/lumbar curve
      final double latShift =
          curveAmp == 0 ? 0 : curveAmp * math.sin(t * math.pi * 1.45);
      final double vx = cx + latShift;
      final bool isLumbar = i >= 13 && i <= 17;
      final bool isSacrum = i >= 18;
      final double vw =
          isSacrum
              ? (24.0 - (i - 18) * 3.2).clamp(6.0, 24.0)
              : isLumbar
              ? 18.0
              : (11.5 + t * 5.0);
      final double vh = math.max(5.0, stepY * 0.72);

      // Transverse process wings
      if (!isSacrum) {
        canvas.drawLine(
          Offset(vx - vw * 0.78, vy),
          Offset(vx + vw * 0.78, vy),
          vStroke,
        );
      }
      final RRect body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(vx, vy), width: vw, height: vh),
        const Radius.circular(2.2),
      );
      canvas.drawRRect(body, vFill);
      canvas.drawRRect(body, vStroke);
      // Spinous process dot
      canvas.drawCircle(Offset(vx, vy), 1.0, Paint()..color = _vertebraStroke);

      // Key vertebral level tags (C7, T1, T6, T12, L1, L5, S1)
      if (i == 0 ||
          i == 1 ||
          i == 6 ||
          i == 12 ||
          i == 13 ||
          i == 17 ||
          i == 18) {
        _drawLabel(
          canvas,
          vertLabels[i],
          Offset(vx + vw * 0.85 + 3, vy),
          color: _vertebraStroke,
          fontSize: 7.0,
        );
      }
    }

    // 3. All 7 horizontal measurement lines with ○ Circle (left) and △ Triangle (right)
    for (final SpinalAnteriorLevelSpec lvl
        in SpinalBraceSheetWidget.anteriorLevels) {
      final double y = top + h * lvl.yFraction;
      final bool circActive = activeKey == 'circ_${lvl.key}';
      final bool widthActive = activeKey == 'width_${lvl.key}';
      final bool circFilled = filledKeys.contains('circ_${lvl.key}');
      final bool widthFilled = filledKeys.contains('width_${lvl.key}');
      final Color lineColor = (circActive || widthActive) ? _accent : _guide;

      final double leftCircleX = rect.left + 14;
      final double rightTriX = rect.right - 16;

      canvas.drawLine(
        Offset(leftCircleX + 8, y),
        Offset(rightTriX - 8, y),
        Paint()
          ..color = lineColor.withValues(
            alpha: (circActive || widthActive) ? 0.95 : 0.72,
          )
          ..strokeWidth = (circActive || widthActive) ? 2.0 : 1.2,
      );

      // Left ○ Circle (Circumference)
      _drawCircleBadge(
        canvas,
        Offset(leftCircleX, y),
        7.5,
        active: circActive,
        filled: circFilled,
      );

      // Right △ Triangle (Width)
      _drawTriangleBadge(
        canvas,
        Offset(rightTriX, y),
        7.5,
        active: widthActive,
        filled: widthFilled,
      );

      // Clean anatomical level label
      _drawLabel(
        canvas,
        lvl.label,
        Offset(leftCircleX + 12, y - 8),
        color: (circActive || widthActive) ? _accent : _ink,
        fontSize: 8.2,
        bold: circActive || widthActive,
      );
    }

    _drawLabel(
      canvas,
      'Anterior Coronal (○ Circ / △ Width)',
      Offset(cx, top + 6),
      color: _ink,
      center: true,
      fontSize: 8.8,
      bold: true,
    );
  }

  void _paintLateralSagittal(Canvas canvas, Rect rect) {
    final double cx = rect.center.dx;
    final double w = rect.width;
    final double h = rect.height;
    final double top = rect.top;

    final Paint bodyLine =
        Paint()
          ..color = _ink
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;

    // 1. Clean lateral sagittal profile (facing right: posterior on left, anterior on right)
    final double postX = cx - w * 0.12;
    final double antX = cx + w * 0.11;
    final Path profile =
        Path()
          // Posterior back curve: neck -> thoracic kyphosis -> lumbar lordosis -> gluteal curve
          ..moveTo(postX + 6, top + h * 0.14)
          ..cubicTo(
            postX - 10,
            top + h * 0.28,
            postX - 6,
            top + h * 0.44,
            postX + 6,
            top + h * 0.59,
          )
          ..cubicTo(
            postX - 12,
            top + h * 0.72,
            postX - 14,
            top + h * 0.86,
            postX + 2,
            top + h * 0.96,
          )
          // Anterior chest/abdomen curve: sternal notch -> chest -> xiphoid -> waist -> pubis
          ..moveTo(antX - 4, top + h * 0.15)
          ..cubicTo(
            antX + 12,
            top + h * 0.28,
            antX + 10,
            top + h * 0.46,
            antX + 3,
            top + h * 0.61,
          )
          ..cubicTo(
            antX + 10,
            top + h * 0.74,
            antX + 4,
            top + h * 0.86,
            antX - 2,
            top + h * 0.96,
          );
    canvas.drawPath(profile, bodyLine);

    // Scapula outline (posterior upper trunk)
    final Path scapula =
        Path()
          ..moveTo(postX + 4, top + h * 0.21)
          ..quadraticBezierTo(
            postX + 22,
            top + h * 0.23,
            postX + 18,
            top + h * 0.37,
          )
          ..quadraticBezierTo(
            postX + 8,
            top + h * 0.40,
            postX + 4,
            top + h * 0.21,
          )
          ..close();
    canvas.drawPath(scapula, bodyLine);

    // Lateral pelvis / iliac crest / acetabulum outline
    final Path pelvis =
        Path()
          ..moveTo(cx - 12, top + h * 0.68)
          ..cubicTo(
            cx - 16,
            top + h * 0.76,
            cx - 10,
            top + h * 0.86,
            cx - 2,
            top + h * 0.84,
          )
          ..cubicTo(
            cx + 8,
            top + h * 0.86,
            cx + 14,
            top + h * 0.74,
            cx + 8,
            top + h * 0.67,
          )
          ..quadraticBezierTo(cx, top + h * 0.63, cx - 12, top + h * 0.68)
          ..close();
    canvas.drawPath(pelvis, Paint()..color = _vertebraFill);
    canvas.drawPath(pelvis, bodyLine);

    // 2. Full sagittal S-curve vertebral column (ALL 24 vertebrae C7-T12-L5-Sacrum-Coccyx!)
    final Paint vFill = Paint()..color = _vertebraFill;
    final Paint vStroke =
        Paint()
          ..color = _vertebraStroke
          ..strokeWidth = 0.9
          ..style = PaintingStyle.stroke;

    const int totalVerts = 24;
    final double spineTop = top + h * 0.16;
    final double spineBot = top + h * 0.85;
    final double stepY = (spineBot - spineTop) / totalVerts;
    for (int i = 0; i < totalVerts; i++) {
      final double t = i / (totalVerts - 1);
      final double vy = spineTop + i * stepY;
      // Natural S-curve: thoracic kyphosis (posterior), lumbar lordosis (anterior), sacral curve
      final double sCurve =
          t < 0.55
              ? -5.5 * math.sin((t / 0.55) * math.pi)
              : t < 0.82
              ? 4.8 * math.sin(((t - 0.55) / 0.27) * math.pi)
              : -4.2 * ((t - 0.82) / 0.18);
      final double vx = postX + 10 + sCurve;
      final double vw = i >= 18 ? (9.0 - (i - 18) * 1.1).clamp(3.5, 9.0) : 8.5;
      final double vh = math.max(4.5, stepY * 0.70);
      final RRect body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(vx, vy), width: vw, height: vh),
        const Radius.circular(1.6),
      );
      canvas.drawRRect(body, vFill);
      canvas.drawRRect(body, vStroke);
      // Posterior spinous process tick
      canvas.drawLine(
        Offset(vx - vw / 2, vy),
        Offset(vx - vw / 2 - 4.0, vy + 1.5),
        vStroke,
      );
    }

    // 3. Waist reference horizontal baseline
    final double waistY = top + h * 0.61;
    canvas.drawLine(
      Offset(rect.left + 12, waistY),
      Offset(rect.right - 12, waistY),
      Paint()
        ..color = _guide.withValues(alpha: 0.75)
        ..strokeWidth = 1.4,
    );
    _drawLabel(
      canvas,
      'Waist',
      Offset(cx - 22, waistY - 8),
      color: _ink,
      fontSize: 8.2,
      bold: true,
    );

    // 4. Vertical □ Square Height tracks (Posterior on left, Anterior on right)
    for (final SpinalHeightSpec hs in SpinalBraceSheetWidget.heightSpecs) {
      final bool active = activeKey == 'ht_${hs.key}';
      final bool filled = filledKeys.contains('ht_${hs.key}');
      final Color c = active ? _accent : _guide;
      final double trackX =
          hs.isPosterior
              ? (hs.lane == 1 ? rect.left + 14 : rect.left + 36)
              : (hs.lane == 1 ? rect.right - 14 : rect.right - 36);
      final double y1 = top + h * hs.yStartFrac;
      final double y2 = top + h * hs.yEndFrac;
      final double anchorX = hs.isPosterior ? postX : antX;

      final Paint lp =
          Paint()
            ..color = c.withValues(alpha: active ? 0.95 : 0.70)
            ..strokeWidth = active ? 2.0 : 1.15;

      // Vertical bar + horizontal leader line to landmark
      canvas.drawLine(Offset(trackX, y1), Offset(trackX, y2), lp);
      final double landmarkY = hs.yStartFrac < 0.61 ? y1 : y2;
      canvas.drawLine(
        Offset(trackX, landmarkY),
        Offset(anchorX, landmarkY),
        lp,
      );

      // □ Square badge at landmark end
      _drawSquareBadge(
        canvas,
        Offset(trackX, landmarkY),
        6.5,
        active: active,
        filled: filled,
      );

      // Compact landmark caption
      final String shortName = hs.label
          .replaceAll(' to Waist', '')
          .replaceAll('Waist to ', '');
      _drawLabel(
        canvas,
        shortName,
        Offset(hs.isPosterior ? trackX + 10 : trackX - 10, landmarkY - 7),
        color: active ? _accent : _ink,
        alignRight: !hs.isPosterior,
        fontSize: 7.4,
        bold: active,
      );
    }

    _drawLabel(
      canvas,
      'Lateral Sagittal (□ Heights)',
      Offset(cx, top + 6),
      color: _ink,
      center: true,
      fontSize: 8.8,
      bold: true,
    );
  }

  void _drawCircleBadge(
    Canvas canvas,
    Offset c,
    double r, {
    required bool active,
    required bool filled,
  }) {
    final Color color = active || filled ? _accent : _guide;
    if (active || filled) {
      canvas.drawCircle(c, r, Paint()..color = color.withValues(alpha: 0.22));
    }
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = color
        ..strokeWidth = active ? 2.0 : 1.35
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawTriangleBadge(
    Canvas canvas,
    Offset c,
    double r, {
    required bool active,
    required bool filled,
  }) {
    final Color color = active || filled ? _accent : _guide;
    final Path tri =
        Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r, c.dy + r * 0.8)
          ..lineTo(c.dx - r, c.dy + r * 0.8)
          ..close();
    if (active || filled) {
      canvas.drawPath(tri, Paint()..color = color.withValues(alpha: 0.22));
    }
    canvas.drawPath(
      tri,
      Paint()
        ..color = color
        ..strokeWidth = active ? 2.0 : 1.35
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawSquareBadge(
    Canvas canvas,
    Offset c,
    double r, {
    required bool active,
    required bool filled,
  }) {
    final Color color = active || filled ? _accent : _guide;
    final Rect sq = Rect.fromCenter(center: c, width: r * 2, height: r * 2);
    if (active || filled) {
      canvas.drawRect(sq, Paint()..color = color.withValues(alpha: 0.22));
    }
    canvas.drawRect(
      sq,
      Paint()
        ..color = color
        ..strokeWidth = active ? 2.0 : 1.35
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset pos, {
    required Color color,
    bool center = false,
    bool alignRight = false,
    double fontSize = 8.0,
    bool bold = false,
  }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          color: color,
        ),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 94);
    final double dx =
        center
            ? pos.dx - tp.width / 2
            : alignRight
            ? pos.dx - tp.width
            : pos.dx;
    tp.paint(canvas, Offset(dx, pos.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant SpinalBraceSheetPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.sideBySide != sideBySide ||
        oldDelegate.activeKey != activeKey ||
        oldDelegate.filledKeys != filledKeys ||
        oldDelegate.primaryCobbDeg != primaryCobbDeg;
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/clinical_constants.dart';
import '../../../core/utilities/unit_converter.dart';
import '../../../core/widgets/clinical_card.dart';
import '../../../shared/themes/app_typography.dart';
import '../../cases/presentation/widgets/searchable_device_field.dart';
import '../domain/anatomical_diagram_models.dart';
import 'anatomical_diagram_painter.dart';
import 'clinical_sheet_diagram_painter.dart';

/// Callback emitting a single measurement change from any anatomical diagram pill.
typedef DiagramValueChanged =
    void Function({
      required String measurementName,
      required MeasurementType measurementType,
      required MeasurementMethod measurementMethod,
      required String side,
      required String unit,
      required double? numericValue,
    });

/// Full interactive anatomical measurement sheet:
/// 1) Circumferential wireframe levels (every 1 inch, pixel-aligned callout pills)
/// 2) Longitudinal Sound vs Affected bilateral brackets + live auto-deltas
/// 3) AP / ML calliper diameter pill row
class InteractiveMeasurementDiagrams extends StatefulWidget {
  const InteractiveMeasurementDiagrams({
    super.key,
    required this.family,
    required this.laterality,
    required this.valuesByKey,
    required this.onFamilyChanged,
    required this.onValueChanged,
    this.readOnly = false,
  });

  final DiagramFamily family;
  final String laterality; // right | left | bilateral
  final Map<String, double> valuesByKey;
  final ValueChanged<DiagramFamily> onFamilyChanged;
  final DiagramValueChanged onValueChanged;
  final bool readOnly;

  @override
  State<InteractiveMeasurementDiagrams> createState() =>
      _InteractiveMeasurementDiagramsState();
}

class _InteractiveMeasurementDiagramsState
    extends State<InteractiveMeasurementDiagrams> {
  String _unit = 'in'; // Default inches for 1-inch station familiarity
  StationStepPreset _stepPreset = StationStepPreset.oneInch;
  int _stationCount = 7;
  String _activeSide = 'right';
  int? _activeCircIndex;
  int? _activeLongIndex;
  TransverseSpinalLevel _activeSpinalLevel = TransverseSpinalLevel.waist;
  int? _activeTransverseMetric; // 0=Circ, 1=ML, 2=AP

  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  final Map<String, FocusNode> _focusNodes = <String, FocusNode>{};
  final Set<String> _rawUnitKeys = <String>{};

  @override
  void initState() {
    super.initState();
    _syncActiveSideFromCase();
  }

  @override
  void didUpdateWidget(covariant InteractiveMeasurementDiagrams oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.laterality != widget.laterality) {
      _syncActiveSideFromCase();
    }
    if (oldWidget.valuesByKey != widget.valuesByKey) {
      _refreshControllersFromMap();
    }
  }

  void _syncActiveSideFromCase() {
    _activeSide = widget.laterality == 'left' ? 'left' : 'right';
  }

  @override
  void dispose() {
    for (final TextEditingController c in _controllers.values) {
      c.dispose();
    }
    for (final FocusNode f in _focusNodes.values) {
      f.dispose();
    }
    super.dispose();
  }

  FocusNode _focusFor(String name, String side) {
    final String k = _keyFor(name, side);
    return _focusNodes.putIfAbsent(k, FocusNode.new);
  }

  void _handleCircCanvasTap(
    Offset localPos,
    double canvasWidth,
    List<CircumferenceStationSpec> stations,
    bool isLeft,
  ) {
    CircumferenceStationSpec? closest;
    double bestDist = double.infinity;
    for (final CircumferenceStationSpec st in stations) {
      final double sx =
          AnatomicalCircumferentialPainter.screenXFraction(
            st,
            isLeftSide: isLeft,
          ) *
          canvasWidth;
      final double dist = (localPos.dx - sx).abs();
      if (dist < bestDist) {
        bestDist = dist;
        closest = st;
      }
    }
    if (closest != null && bestDist < 44) {
      setState(() => _activeCircIndex = closest!.index);
      _focusFor(closest.measurementName, _activeSide).requestFocus();
    }
  }

  String _keyFor(String name, String side) => '${side.toLowerCase()}::$name';

  TextEditingController _ctrlFor(
    String name,
    String side, {
    String? unitOverride,
  }) {
    final String k = _keyFor(name, side);
    if (unitOverride == 'deg' || unitOverride == 'score') {
      _rawUnitKeys.add(k);
    }
    return _controllers.putIfAbsent(k, () {
      final double? rawVal = widget.valuesByKey[k];
      final bool isRaw =
          unitOverride == 'deg' ||
          unitOverride == 'score' ||
          _rawUnitKeys.contains(k);
      final String initial =
          rawVal == null
              ? ''
              : UnitConverter.formatValue(
                isRaw
                    ? rawVal
                    : UnitConverter.convert(
                      value: rawVal,
                      fromUnit: 'mm',
                      toUnit: unitOverride ?? _unit,
                    ),
              );
      return TextEditingController(text: initial);
    });
  }

  void _refreshControllersFromMap() {
    for (final MapEntry<String, TextEditingController> e
        in _controllers.entries) {
      final double? rawVal = widget.valuesByKey[e.key];
      final bool isRaw = _rawUnitKeys.contains(e.key);
      final String desired =
          rawVal == null
              ? ''
              : UnitConverter.formatValue(
                isRaw
                    ? rawVal
                    : UnitConverter.convert(
                      value: rawVal,
                      fromUnit: 'mm',
                      toUnit: _unit,
                    ),
              );
      if (e.value.text != desired) {
        e.value.text = desired;
      }
    }
  }

  void _switchUnit(String nextUnit) {
    if (nextUnit == _unit) return;
    setState(() {
      _unit = nextUnit;
      _refreshControllersFromMap();
    });
  }

  void _emitValue({
    required String measurementName,
    required MeasurementType type,
    required MeasurementMethod method,
    required String side,
    required String rawText,
    String? unitOverride,
  }) {
    final String cleaned = rawText.trim();
    final double? parsed = cleaned.isEmpty ? null : double.tryParse(cleaned);
    final String effectiveUnit = unitOverride ?? _unit;
    if (effectiveUnit == 'deg' || effectiveUnit == 'score') {
      _rawUnitKeys.add(_keyFor(measurementName, side));
    }
    widget.onValueChanged(
      measurementName: measurementName,
      measurementType: type,
      measurementMethod: method,
      side: side,
      unit: effectiveUnit,
      numericValue: parsed,
    );
  }

  /// Builds live clinical comparison pills when both Sound & Affected values exist.
  List<String> _buildLiveDeltas(
    List<({int idx, String label, String side})> longSpecs,
    List<CircumferenceStationSpec> stations,
  ) {
    final List<String> notes = <String>[];
    final double? soundOuter =
        widget.valuesByKey[_keyFor(longSpecs[0].label, longSpecs[0].side)];
    final double? affOuter =
        widget.valuesByKey[_keyFor(longSpecs[2].label, longSpecs[2].side)];
    if (soundOuter != null && affOuter != null && soundOuter > 0) {
      final double diffDisp = UnitConverter.convert(
        value: (soundOuter - affOuter).abs(),
        fromUnit: 'mm',
        toUnit: _unit,
      );
      final double ratio = ((affOuter / soundOuter) * 100).clamp(0, 200);
      notes.add(
        'Outer height Δ: ${UnitConverter.formatValue(diffDisp)} $_unit (${ratio.toStringAsFixed(0)}% of sound)',
      );
    }

    final double? soundInner =
        widget.valuesByKey[_keyFor(longSpecs[1].label, longSpecs[1].side)];
    final double? affInner =
        widget.valuesByKey[_keyFor(longSpecs[3].label, longSpecs[3].side)];
    if (soundInner != null && affInner != null && soundInner > 0) {
      final double diffDisp = UnitConverter.convert(
        value: (soundInner - affInner).abs(),
        fromUnit: 'mm',
        toUnit: _unit,
      );
      final double pct = ((affInner / soundInner) * 100).clamp(0, 200);
      notes.add(
        'Segment Δ: ${UnitConverter.formatValue(diffDisp)} $_unit (${pct.toStringAsFixed(0)}% length)',
      );
    }

    // Taper check between proximal (0") and most distal entered circumference (prosthetics only)
    if (!widget.family.isOrthotic) {
      final List<double> enteredCircMm = <double>[
        for (final CircumferenceStationSpec st in stations)
          if (widget.valuesByKey[_keyFor(st.measurementName, _activeSide)] !=
              null)
            widget.valuesByKey[_keyFor(st.measurementName, _activeSide)]!,
      ];
      if (enteredCircMm.length >= 2) {
        final double taperMm = enteredCircMm.first - enteredCircMm.last;
        final double taperDisp = UnitConverter.convert(
          value: taperMm.abs(),
          fromUnit: 'mm',
          toUnit: _unit,
        );
        notes.add(
          taperMm >= 0
              ? 'Prox -> Dist taper: -${UnitConverter.formatValue(taperDisp)} $_unit'
              : 'Bulbous flare: +${UnitConverter.formatValue(taperDisp)} $_unit',
        );
      }
    }
    return notes;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final bool isLeft = _activeSide == 'left';
    final List<CircumferenceStationSpec> stations = buildCircumferenceStations(
      family: widget.family,
      step: _stepPreset,
      count: _stationCount,
    );

    final Set<int> filledCirc = <int>{
      for (final CircumferenceStationSpec s in stations)
        if (widget.valuesByKey.containsKey(
          _keyFor(s.measurementName, _activeSide),
        ))
          s.index,
    };

    final List<({int idx, String label, String side})> longSpecs =
        <({int idx, String label, String side})>[
          (
            idx: 0,
            label: widget.family.soundOuterLabel,
            side: isLeft ? 'right' : 'left',
          ),
          (
            idx: 1,
            label: widget.family.soundInnerLabel,
            side: isLeft ? 'right' : 'left',
          ),
          (idx: 2, label: widget.family.affectedOuterLabel, side: _activeSide),
          (idx: 3, label: widget.family.affectedInnerLabel, side: _activeSide),
        ];

    final Set<int> filledLong = <int>{
      for (final spec in longSpecs)
        if (widget.valuesByKey.containsKey(_keyFor(spec.label, spec.side)))
          spec.idx,
    };

    final List<String> liveDeltas = _buildLiveDeltas(longSpecs, stations);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Compact model selector header bar (replaces cramped 31-chip strip)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                widget.family.isTransverseSpinal
                    ? Icons.straighten_rounded
                    : widget.family.isOrthotic
                    ? Icons.accessibility_new_rounded
                    : Icons.medical_services_outlined,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.family.shortLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${widget.family.group.label} • 3D: ${widget.family.preferred3dModel.label}',
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                key: const ValueKey<String>('change_diagram_model_btn'),
                onPressed: () async {
                  final DiagramFamily? picked =
                      await showClinicalModelPickerSheet(
                        context,
                        current: widget.family,
                        title: 'Select anatomical measurement model',
                      );
                  if (picked != null) {
                    widget.onFamilyChanged(picked);
                  }
                },
                icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                label: Text('Change (${DiagramFamily.values.length})'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SegmentedButton<String>(
              segments: const <ButtonSegment<String>>[
                ButtonSegment(value: 'in', label: Text('in')),
                ButtonSegment(value: 'cm', label: Text('cm')),
                ButtonSegment(value: 'mm', label: Text('mm')),
              ],
              selected: <String>{_unit},
              onSelectionChanged: (Set<String> s) => _switchUnit(s.first),
            ),
            if (widget.family.hasHorizontalTube &&
                widget.family.defaultStationLabels.isEmpty)
              SegmentedButton<StationStepPreset>(
                segments:
                    StationStepPreset.values
                        .map(
                          (StationStepPreset p) =>
                              ButtonSegment(value: p, label: Text(p.label)),
                        )
                        .toList(),
                selected: <StationStepPreset>{_stepPreset},
                onSelectionChanged:
                    (Set<StationStepPreset> s) =>
                        setState(() => _stepPreset = s.first),
              ),
            if (widget.laterality == 'bilateral')
              SegmentedButton<String>(
                segments: const <ButtonSegment<String>>[
                  ButtonSegment(value: 'right', label: Text('Right affected')),
                  ButtonSegment(value: 'left', label: Text('Left affected')),
                ],
                selected: <String>{_activeSide},
                onSelectionChanged:
                    (Set<String> s) => setState(() => _activeSide = s.first),
              ),
          ],
        ),
        const SizedBox(height: 14),

        // 1. Transverse Plane Axial Cross-Section (Spine) OR Horizontal Limb Tube
        //    (Hidden for non-tube devices like HD, SD, Finger, Partial Hand, FO, CO, CTO, Halo-Vest!)
        if (widget.family.isTransverseSpinal)
          _buildTransverseSpinalCard(context, theme, isDark)
        else if (widget.family.hasHorizontalTube)
          ClinicalCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      widget.family.circumferentialTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        TextButton.icon(
                          onPressed:
                              _stationCount > 4
                                  ? () => setState(() => _stationCount--)
                                  : null,
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            size: 16,
                          ),
                          label: const Text('Level'),
                        ),
                        TextButton.icon(
                          onPressed:
                              _stationCount < 12
                                  ? () => setState(() => _stationCount++)
                                  : null,
                          icon: const Icon(Icons.add_circle_outline, size: 16),
                          label: const Text('Level'),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  widget.family.isOrthotic
                      ? 'Intact limb (foot/hand present) • Orthotic landmarks • ${filledCirc.length}/$_stationCount filled • $_unit (saved in mm)'
                      : '${_activeSide == 'left' ? 'Left' : 'Right'} side • ${filledCirc.length}/$_stationCount filled • spaced ${_stepPreset.label} apart • $_unit (saved in mm)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFeatures: AppTypography.tabularFigures,
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    // Ensure at least 78dp per callout station so pills never overlap;
                    // scrolls smoothly horizontally on narrow phones like a clinical chart!
                    final double minWidth = math.max(
                      c.maxWidth,
                      stations.length * 78.0 + 36.0,
                    );
                    const double pillW = 66.0;
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: minWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            RepaintBoundary(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTapUp:
                                    (TapUpDetails d) => _handleCircCanvasTap(
                                      d.localPosition,
                                      minWidth,
                                      stations,
                                      isLeft,
                                    ),
                                child: SizedBox(
                                  width: minWidth,
                                  height: 196,
                                  child: CustomPaint(
                                    key: const ValueKey<String>(
                                      'anatomical_circ_canvas',
                                    ),
                                    painter: AnatomicalCircumferentialPainter(
                                      family: widget.family,
                                      stations: stations,
                                      activeIndex: _activeCircIndex,
                                      filledIndices: filledCirc,
                                      isLeftSide: isLeft,
                                      isDark: isDark,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            // Every rounded grey pill is positioned directly beneath its vertical stem!
                            SizedBox(
                              height: 60,
                              width: minWidth,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children:
                                    stations.map((CircumferenceStationSpec st) {
                                      final double xFrac =
                                          AnatomicalCircumferentialPainter.screenXFraction(
                                            st,
                                            isLeftSide: isLeft,
                                          );
                                      final double left = (xFrac * minWidth -
                                              pillW / 2)
                                          .clamp(0.0, minWidth - pillW);
                                      final bool active =
                                          _activeCircIndex == st.index;
                                      final bool filled = filledCirc.contains(
                                        st.index,
                                      );
                                      return Positioned(
                                        left: left,
                                        top: 0,
                                        width: pillW,
                                        child: _DiagramPillInput(
                                          key: ValueKey<String>(
                                            'circ_pill_${st.index}',
                                          ),
                                          label: st.offsetLabel,
                                          unit: _unit,
                                          width: pillW,
                                          controller: _ctrlFor(
                                            st.measurementName,
                                            _activeSide,
                                          ),
                                          focusNode: _focusFor(
                                            st.measurementName,
                                            _activeSide,
                                          ),
                                          isActive: active,
                                          isFilled: filled,
                                          readOnly: widget.readOnly,
                                          onFocusChange: (bool focused) {
                                            setState(
                                              () =>
                                                  _activeCircIndex =
                                                      focused ? st.index : null,
                                            );
                                          },
                                          onChanged:
                                              (String v) => _emitValue(
                                                measurementName:
                                                    st.measurementName,
                                                type:
                                                    MeasurementType
                                                        .circumference,
                                                method:
                                                    MeasurementMethod
                                                        .measuringTape,
                                                side: _activeSide,
                                                rawText: v,
                                              ),
                                        ),
                                      );
                                    }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                if (minScrollHintVisible(context, stations.length))
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        Icon(
                          Icons.swipe_outlined,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Swipe horizontally to reach all 1-inch levels',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        if (widget.family.isTransverseSpinal || widget.family.hasHorizontalTube)
          const SizedBox(height: 14),

        // 2. Clean Technical Clinical Reference Diagram (matching the 5 reference sheets)
        ClinicalCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                widget.family.longitudinalTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Enter Height / Length and Circumference values matching the reference diagram ($_unit).',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              const ClinicalMeasurementKeyBar(),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  final bool sideBySide = c.maxWidth >= 560;
                  final Widget diagram = RepaintBoundary(
                    child: SizedBox(
                      width: double.infinity,
                      height: 276,
                      child: CustomPaint(
                        key: const ValueKey<String>('anatomical_long_canvas'),
                        size: const Size(double.infinity, 276),
                        painter: AnatomicalLongitudinalPainter(
                          family: widget.family,
                          isLeftAffected: isLeft,
                          activeFieldIndex: _activeLongIndex,
                          filledIndices: filledLong,
                          isDark: isDark,
                          primaryCobbDeg:
                              widget.family.isTransverseSpinal
                                  ? widget.valuesByKey[_keyFor(
                                    DiagramFamily.scoliosisMetrics.first.label,
                                    'midline',
                                  )]
                                  : null,
                        ),
                      ),
                    ),
                  );
                  final Widget inputs = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children:
                        longSpecs.map((spec) {
                          final bool active = _activeLongIndex == spec.idx;
                          final bool filled = filledLong.contains(spec.idx);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _LabeledPillRow(
                              key: ValueKey<String>('long_pill_${spec.idx}'),
                              label: spec.label,
                              sideTag:
                                  spec.idx < 2
                                      ? 'Sound (${spec.side[0].toUpperCase()})'
                                      : 'Affected (${spec.side[0].toUpperCase()})',
                              unit: _unit,
                              controller: _ctrlFor(spec.label, spec.side),
                              isActive: active,
                              isFilled: filled,
                              readOnly: widget.readOnly,
                              onFocusChange: (bool f) {
                                setState(
                                  () => _activeLongIndex = f ? spec.idx : null,
                                );
                              },
                              onChanged:
                                  (String v) => _emitValue(
                                    measurementName: spec.label,
                                    type: MeasurementType.landmarkToLandmark,
                                    method: MeasurementMethod.measuringTape,
                                    side: spec.side,
                                    rawText: v,
                                  ),
                            ),
                          );
                        }).toList(),
                  );

                  if (sideBySide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(flex: 5, child: diagram),
                        const SizedBox(width: 16),
                        Expanded(flex: 5, child: inputs),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      diagram,
                      const SizedBox(height: 12),
                      inputs,
                    ],
                  );
                },
              ),
              if (liveDeltas.isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children:
                      liveDeltas
                          .map(
                            (String note) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                note,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: AppTypography.tabularFigures,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                ),
              ],
              const Divider(height: 24),
              // Named Tape Circumference inputs for non-tube models (HD, SD, Partial Hand, Finger, FO, CO, CTO, Halo-Vest, etc.)
              if (!widget.family.hasHorizontalTube &&
                  !widget.family.isTransverseSpinal &&
                  widget.family.defaultStationLabels.isNotEmpty) ...<Widget>[
                Text(
                  'Circumferences (Tape • $_unit)',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children:
                      widget.family.defaultStationLabels.asMap().entries.map((
                        MapEntry<int, String> entry,
                      ) {
                        final String mName =
                            '${widget.family.shortLabel} Circ @ ${entry.value}';
                        final bool filled = widget.valuesByKey.containsKey(
                          _keyFor(mName, _activeSide),
                        );
                        return _DiagramPillInput(
                          key: ValueKey<String>('non_tube_circ_${entry.key}'),
                          label: entry.value,
                          unit: _unit,
                          width: 142,
                          controller: _ctrlFor(mName, _activeSide),
                          isActive: false,
                          isFilled: filled,
                          readOnly: widget.readOnly,
                          onFocusChange: (_) {},
                          onChanged:
                              (String v) => _emitValue(
                                measurementName: mName,
                                type: MeasurementType.circumference,
                                method: MeasurementMethod.measuringTape,
                                side: _activeSide,
                                rawText: v,
                              ),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 12),
                const Divider(height: 16),
              ],
              if (widget.family.isTransverseSpinal) ...<Widget>[
                Text(
                  'Scoliosis clinical parameters (Cobb, ATR, Risser)',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Primary Cobb angle updates the coronal spine diagram live above.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children:
                      DiagramFamily.scoliosisMetrics.map((
                        ScoliosisMetricSpec metric,
                      ) {
                        final String unitText =
                            metric.isAngle
                                ? 'deg'
                                : (metric.unit == 'score' ? 'score' : _unit);
                        final String? override =
                            metric.isAngle
                                ? 'deg'
                                : (metric.unit == 'score' ? 'score' : null);
                        final bool filled = widget.valuesByKey.containsKey(
                          _keyFor(metric.label, 'midline'),
                        );
                        return _DiagramPillInput(
                          key: ValueKey<String>('scol_pill_${metric.code}'),
                          label: metric.label,
                          unit: unitText,
                          width: 148,
                          controller: _ctrlFor(
                            metric.label,
                            'midline',
                            unitOverride: override,
                          ),
                          isActive: false,
                          isFilled: filled,
                          readOnly: widget.readOnly,
                          onFocusChange: (_) {},
                          onChanged:
                              (String v) => _emitValue(
                                measurementName: metric.label,
                                type: metric.type,
                                method: metric.method,
                                side: 'midline',
                                rawText: v,
                                unitOverride: override,
                              ),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 12),
                const Divider(height: 16),
              ],
              Text(
                'Calliper diameters (AP / ML / Angles)',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children:
                    widget.family.diameterSpecs.map((DiagramDiameterSpec spec) {
                      final String effectiveUnit = spec.unitOverride ?? _unit;
                      final bool filled = widget.valuesByKey.containsKey(
                        _keyFor(spec.label, _activeSide),
                      );
                      return _DiagramPillInput(
                        key: ValueKey<String>('diam_pill_${spec.code}'),
                        label: spec.label,
                        unit: effectiveUnit,
                        width: 142,
                        controller: _ctrlFor(
                          spec.label,
                          _activeSide,
                          unitOverride: spec.unitOverride,
                        ),
                        isActive: false,
                        isFilled: filled,
                        readOnly: widget.readOnly,
                        onFocusChange: (_) {},
                        onChanged:
                            (String v) => _emitValue(
                              measurementName: spec.label,
                              type: spec.type,
                              method: spec.method,
                              side: _activeSide,
                              rawText: v,
                              unitOverride: spec.unitOverride,
                            ),
                      );
                    }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransverseSpinalCard(
    BuildContext context,
    ThemeData theme,
    bool isDark,
  ) {
    final TransverseSpinalLevel lvl = _activeSpinalLevel;
    return ClinicalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            widget.family.circumferentialTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Axial view (Anterior top, Posterior bottom) — select level to record Circumference, ML, and AP ($_unit).',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  TransverseSpinalLevel.values
                      .map(
                        (TransverseSpinalLevel item) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            key: ValueKey<String>('spinal_level_${item.value}'),
                            label: Text(item.label),
                            selected: _activeSpinalLevel == item,
                            onSelected:
                                (_) =>
                                    setState(() => _activeSpinalLevel = item),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
          const SizedBox(height: 12),
          RepaintBoundary(
            child: SizedBox(
              width: double.infinity,
              height: 210,
              child: CustomPaint(
                key: const ValueKey<String>('transverse_spinal_canvas'),
                size: const Size(double.infinity, 210),
                painter: TransverseSpinalDiagramPainter(
                  level: lvl,
                  isDark: isDark,
                  activeMetric: _activeTransverseMetric,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: <Widget>[
              _DiagramPillInput(
                key: ValueKey<String>('spinal_circ_${lvl.value}'),
                label: 'Circumference',
                unit: _unit,
                width: 112,
                controller: _ctrlFor(lvl.circumferenceName, 'midline'),
                isActive: _activeTransverseMetric == 0,
                isFilled: widget.valuesByKey.containsKey(
                  _keyFor(lvl.circumferenceName, 'midline'),
                ),
                readOnly: widget.readOnly,
                onFocusChange:
                    (bool f) =>
                        setState(() => _activeTransverseMetric = f ? 0 : null),
                onChanged:
                    (String v) => _emitValue(
                      measurementName: lvl.circumferenceName,
                      type: MeasurementType.circumference,
                      method: MeasurementMethod.measuringTape,
                      side: 'midline',
                      rawText: v,
                    ),
              ),
              _DiagramPillInput(
                key: ValueKey<String>('spinal_ml_${lvl.value}'),
                label: 'ML width',
                unit: _unit,
                width: 112,
                controller: _ctrlFor(lvl.mlName, 'midline'),
                isActive: _activeTransverseMetric == 1,
                isFilled: widget.valuesByKey.containsKey(
                  _keyFor(lvl.mlName, 'midline'),
                ),
                readOnly: widget.readOnly,
                onFocusChange:
                    (bool f) =>
                        setState(() => _activeTransverseMetric = f ? 1 : null),
                onChanged:
                    (String v) => _emitValue(
                      measurementName: lvl.mlName,
                      type: MeasurementType.mlDiameter,
                      method: MeasurementMethod.anthropometer,
                      side: 'midline',
                      rawText: v,
                    ),
              ),
              _DiagramPillInput(
                key: ValueKey<String>('spinal_ap_${lvl.value}'),
                label: 'AP depth',
                unit: _unit,
                width: 112,
                controller: _ctrlFor(lvl.apName, 'midline'),
                isActive: _activeTransverseMetric == 2,
                isFilled: widget.valuesByKey.containsKey(
                  _keyFor(lvl.apName, 'midline'),
                ),
                readOnly: widget.readOnly,
                onFocusChange:
                    (bool f) =>
                        setState(() => _activeTransverseMetric = f ? 2 : null),
                onChanged:
                    (String v) => _emitValue(
                      measurementName: lvl.apName,
                      type: MeasurementType.apDiameter,
                      method: MeasurementMethod.anthropometer,
                      side: 'midline',
                      rawText: v,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool minScrollHintVisible(BuildContext context, int stationCount) {
    final double w = MediaQuery.sizeOf(context).width;
    return w < stationCount * 78.0 + 70.0;
  }
}

class _DiagramPillInput extends StatelessWidget {
  const _DiagramPillInput({
    super.key,
    required this.label,
    required this.unit,
    required this.controller,
    required this.isActive,
    required this.isFilled,
    required this.readOnly,
    required this.onFocusChange,
    required this.onChanged,
    this.focusNode,
    this.width = 66,
  });

  final String label;
  final String unit;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool isActive;
  final bool isFilled;
  final bool readOnly;
  final ValueChanged<bool> onFocusChange;
  final ValueChanged<String> onChanged;
  final double width;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color bg =
        isActive || isFilled
            ? theme.colorScheme.primary.withValues(alpha: isDark ? 0.20 : 0.10)
            : theme.colorScheme.surfaceContainerHighest;
    final Color border =
        isActive
            ? theme.colorScheme.primary
            : isFilled
            ? theme.colorScheme.primary.withValues(alpha: 0.55)
            : theme.colorScheme.outline.withValues(alpha: 0.75);

    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Focus(
            onFocusChange: onFocusChange,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              readOnly: readOnly,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: AppTypography.tabularFigures,
              ),
              onChanged: onChanged,
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: bg,
                hintText: '-',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(color: border, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(color: border, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary,
                    width: 2.0,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledPillRow extends StatelessWidget {
  const _LabeledPillRow({
    super.key,
    required this.label,
    required this.sideTag,
    required this.unit,
    required this.controller,
    required this.isActive,
    required this.isFilled,
    required this.readOnly,
    required this.onFocusChange,
    required this.onChanged,
  });

  final String label;
  final String sideTag;
  final String unit;
  final TextEditingController controller;
  final bool isActive;
  final bool isFilled;
  final bool readOnly;
  final ValueChanged<bool> onFocusChange;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(sideTag, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _DiagramPillInput(
          label: unit,
          unit: unit,
          width: 88,
          controller: controller,
          isActive: isActive,
          isFilled: isFilled,
          readOnly: readOnly,
          onFocusChange: onFocusChange,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

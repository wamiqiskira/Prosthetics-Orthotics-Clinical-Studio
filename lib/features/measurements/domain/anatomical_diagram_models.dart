import 'dart:convert';

import '../../../core/constants/clinical_constants.dart';

/// Anatomical diagram families for P&O clinical measurement sheets.
///
/// Crucially separates **prosthetic** (residual limb) diagrams from
/// **orthotic** (intact foot/hand present) diagrams with device-specific
/// proximal/distal spans and named clinical landmarks, plus a dedicated
/// **transverse-plane & scoliosis** assessment for spinal orthoses.
enum DiagramFamily {
  bkProsthetic(
    'bk_prosthetic',
    'Below knee (BK)',
    'Below knee circumferential (affected side)',
    'Below knee longitudinal (sound vs affected)',
    'MPT',
    'Ischium / trochanter to floor',
    'MPT / knee joint to floor',
    'Ischium to distal end',
    'MPT to distal end',
    isOrthotic: false,
    isTransverseSpinal: false,
  ),
  akProsthetic(
    'ak_prosthetic',
    'Above knee (AK)',
    'Above knee circumferential (affected side)',
    'Above knee longitudinal (sound vs affected)',
    'Ischial level',
    'Ischial tuberosity to floor',
    'Knee joint center to floor',
    'Ischial tuberosity to distal end',
    'Greater trochanter to distal end',
    isOrthotic: false,
    isTransverseSpinal: false,
  ),
  upperLimbProsthetic(
    'upper_limb_prosthetic',
    'Upper limb (BE/AE)',
    'Upper limb circumferential (affected side)',
    'Upper limb longitudinal (sound vs affected)',
    'Epicondyle / Axilla',
    'Acromion to fingertip (sound)',
    'Elbow / olecranon to wrist (sound)',
    'Acromion to distal end (affected)',
    'Olecranon / epicondyle to distal end',
    isOrthotic: false,
    isTransverseSpinal: false,
  ),
  afoOrthotic(
    'afo_orthotic',
    'AFO / FO / SMO',
    'AFO circumferential levels (intact foot)',
    'AFO longitudinal heights (intact limb)',
    '2 cm < Fib head',
    'Fibular head to floor',
    'Medial malleolus to floor',
    'Lateral malleolus to floor',
    'Foot length (heel–toe)',
    isOrthotic: true,
    isTransverseSpinal: false,
  ),
  koOrthotic(
    'ko_orthotic',
    'KO (Knee)',
    'KO circumferential levels (around knee)',
    'KO longitudinal span (intact limb)',
    'Knee / Patella',
    'Thigh trimline to knee',
    'Knee to calf trimline',
    'Trochanter to knee',
    'Knee to floor',
    isOrthotic: true,
    isTransverseSpinal: false,
  ),
  kafoOrthotic(
    'kafo_orthotic',
    'KAFO',
    'KAFO circumferential levels (ischium to foot)',
    'KAFO longitudinal heights (intact limb)',
    'Ischial / Prox thigh',
    'Ischial tuberosity to floor',
    'Ischial tuberosity to knee',
    'Knee center to med. malleolus',
    'Knee center to floor',
    isOrthotic: true,
    isTransverseSpinal: false,
  ),
  hkafoOrthotic(
    'hkafo_orthotic',
    'HKAFO / Hip',
    'HKAFO circumferential levels (waist to foot)',
    'HKAFO longitudinal heights (intact limb)',
    'Waist / Iliac crest',
    'Waist / Iliac crest to trochanter',
    'Trochanter / Ischium to knee',
    'Knee center to floor',
    'Total waist to floor',
    isOrthotic: true,
    isTransverseSpinal: false,
  ),
  upperLimbOrthotic(
    'upper_limb_orthotic',
    'Upper limb (WHO/EO/SO)',
    'Upper limb orthotic levels (intact hand)',
    'Upper limb orthotic lengths (intact arm)',
    'Axilla / Prox arm',
    'Acromion to olecranon',
    'Olecranon to wrist styloid',
    'Wrist to palmar crease',
    'Wrist to fingertip',
    isOrthotic: true,
    isTransverseSpinal: false,
  ),
  spinalOrthotic(
    'spinal_orthotic',
    'Spine / Scoliosis',
    'Trunk transverse plane cross-section',
    'Coronal spine & scoliosis assessment',
    'Iliac crest',
    'Sternal notch to pubis',
    'Axilla to iliac crest',
    'C7 to sacrum (posterior)',
    'Scapula to trochanter',
    isOrthotic: true,
    isTransverseSpinal: true,
  );

  const DiagramFamily(
    this.value,
    this.shortLabel,
    this.circumferentialTitle,
    this.longitudinalTitle,
    this.originLandmarkLabel,
    this.soundOuterLabel,
    this.soundInnerLabel,
    this.affectedOuterLabel,
    this.affectedInnerLabel, {
    required this.isOrthotic,
    required this.isTransverseSpinal,
  });

  final String value;
  final String shortLabel;
  final String circumferentialTitle;
  final String longitudinalTitle;
  final String originLandmarkLabel;
  final String soundOuterLabel;
  final String soundInnerLabel;
  final String affectedOuterLabel;
  final String affectedInnerLabel;
  final bool isOrthotic;
  final bool isTransverseSpinal;

  /// Automatically selects the clinically accurate diagram sheet from case metadata.
  static DiagramFamily fromCase({
    required String domain,
    required String anatomicalRegion,
    String? deviceName,
  }) {
    final String dev = (deviceName ?? '').toLowerCase();
    final String dom = domain.toLowerCase();
    final String reg = anatomicalRegion.toLowerCase();

    if (reg == 'spine_trunk' ||
        dev.contains('tlso') ||
        dev.contains('lso') ||
        dev.contains('scoliosis') ||
        dev.contains('boston') ||
        dev.contains('milwaukee') ||
        dev.contains('jewett') ||
        dev.contains('spinal') ||
        dev.contains('cto') ||
        dev.contains('cash')) {
      return DiagramFamily.spinalOrthotic;
    }

    if (reg == 'upper_limb' ||
        dev.contains('transradial') ||
        dev.contains('below elbow') ||
        dev.contains('transhumeral') ||
        dev.contains('above elbow') ||
        dev.contains('shoulder') ||
        dev.contains('wrist') ||
        dev.contains('hand') ||
        dev.contains('who') ||
        dev.contains('thumb') ||
        dev.contains('finger') ||
        dev.contains('elbow')) {
      return dom == 'orthotics'
          ? DiagramFamily.upperLimbOrthotic
          : DiagramFamily.upperLimbProsthetic;
    }

    if (dom == 'orthotics') {
      if (dev.contains('hkafo') ||
          dev.contains('rgo') ||
          dev.contains('hip abduction') ||
          dev.contains('hip positioning') ||
          dev.contains('hip spica') ||
          dev.contains('hip-knee') ||
          dev.contains('hip orthos')) {
        return DiagramFamily.hkafoOrthotic;
      }
      if (dev.contains('kafo')) {
        return DiagramFamily.kafoOrthotic;
      }
      if (dev.contains('(ko)') ||
          RegExp(r'\bko\b').hasMatch(dev) ||
          dev.contains('knee immobil') ||
          dev.contains('hinged knee') ||
          dev.contains('rom brace') ||
          dev.contains('acl') ||
          dev.contains('pcl') ||
          dev.contains('unloader') ||
          dev.contains('patellar') ||
          dev.contains('recurvatum')) {
        return DiagramFamily.koOrthotic;
      }
      return DiagramFamily.afoOrthotic;
    }

    if (dev.contains('transfemoral') ||
        dev.contains('above knee') ||
        dev.contains('(ak)') ||
        dev.contains('hip disartic') ||
        dev.contains('hemipelvectomy')) {
      return DiagramFamily.akProsthetic;
    }
    return DiagramFamily.bkProsthetic;
  }

  /// Named clinical landmark labels for orthotic circumferential stations.
  List<String> get defaultStationLabels => switch (this) {
    DiagramFamily.afoOrthotic => const <String>[
      '2cm < Fib head',
      'Max calf',
      'Mid calf',
      'Supramalleolar',
      'Across malleoli',
      'Heel-instep',
      'Forefoot (MTH)',
    ],
    DiagramFamily.koOrthotic => const <String>[
      '+6" Thigh',
      '+4" Thigh',
      '+2" Thigh',
      'Knee / Patella',
      '-2" Calf',
      '-4" Calf',
      '-6" Calf',
    ],
    DiagramFamily.kafoOrthotic => const <String>[
      'Ischial / Prox thigh',
      'Mid thigh',
      'Distal thigh',
      'Knee joint',
      'Below fib head',
      'Supramalleolar',
      'Heel-instep',
    ],
    DiagramFamily.hkafoOrthotic => const <String>[
      'Waist',
      'Pelvis / Troch',
      'Ischial / Prox thigh',
      'Mid thigh',
      'Knee joint',
      'Max calf',
      'Ankle / Malleoli',
    ],
    DiagramFamily.upperLimbOrthotic => const <String>[
      'Axilla / Prox arm',
      'Mid arm',
      'Elbow / Epicondyles',
      'Prox forearm',
      'Mid forearm',
      'Wrist',
      'Palm / MP joints',
    ],
    _ => const <String>[],
  };

  /// AP / ML calliper diameter & angle fields displayed beneath longitudinal view.
  List<DiagramDiameterSpec> get diameterSpecs => switch (this) {
    DiagramFamily.bkProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'bk_ml_knee',
        label: 'ML at knee (MPT)',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'bk_ap_mpt',
        label: 'AP at MPT',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'bk_ml_dist',
        label: 'Distal ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.akProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ak_ml_prox',
        label: 'Proximal ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ak_ap_isch',
        label: 'AP at ischium',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ak_ml_dist',
        label: 'Distal ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.upperLimbProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ul_ml_prox',
        label: 'Proximal ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ul_ap_prox',
        label: 'Proximal AP',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ul_ml_elbow',
        label: 'Epicondyle ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.afoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'afo_ml_ankle',
        label: 'Across malleoli ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'afo_heel_w',
        label: 'Heel width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'afo_mth_w',
        label: 'Forefoot / MTH width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'afo_ankle_deg',
        label: 'Ankle angle (°)',
        type: MeasurementType.angle,
        method: MeasurementMethod.goniometer,
        unitOverride: 'deg',
      ),
    ],
    DiagramFamily.koOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ko_ml_condyle',
        label: 'Across femoral condyles ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ko_ap_knee',
        label: 'Knee AP',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ko_flex_rom',
        label: 'Knee flexion ROM (°)',
        type: MeasurementType.rangeOfMotion,
        method: MeasurementMethod.goniometer,
        unitOverride: 'deg',
      ),
    ],
    DiagramFamily.kafoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'kafo_ml_isch',
        label: 'Across ischial tuberosity ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'kafo_ap_thigh',
        label: 'Proximal thigh AP',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'kafo_ml_knee',
        label: 'Across knee ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'kafo_ml_ankle',
        label: 'Across malleoli ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'kafo_foot_len',
        label: 'Foot length',
        type: MeasurementType.linearLength,
        method: MeasurementMethod.measuringTape,
      ),
    ],
    DiagramFamily.hkafoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'hkafo_ml_asis',
        label: 'Pelvic / ASIS ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.anthropometer,
      ),
      DiagramDiameterSpec(
        code: 'hkafo_ml_troch',
        label: 'Greater trochanter ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.anthropometer,
      ),
      DiagramDiameterSpec(
        code: 'hkafo_ml_isch',
        label: 'Across ischial tuberosity ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'hkafo_ml_knee',
        label: 'Across knee ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'hkafo_ml_ankle',
        label: 'Across malleoli ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'hkafo_foot_len',
        label: 'Foot length',
        type: MeasurementType.linearLength,
        method: MeasurementMethod.measuringTape,
      ),
    ],
    DiagramFamily.upperLimbOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ulo_ml_epic',
        label: 'Epicondyle ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ulo_ml_wrist',
        label: 'Wrist ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ulo_ap_wrist',
        label: 'Wrist AP',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ulo_palm_w',
        label: 'Palm / MP width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.spinalOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'sp_ml_axilla',
        label: 'Axilla ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.anthropometer,
      ),
      DiagramDiameterSpec(
        code: 'sp_ap_chest',
        label: 'Chest AP',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.anthropometer,
      ),
      DiagramDiameterSpec(
        code: 'sp_ml_pelvis',
        label: 'Trochanter ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.anthropometer,
      ),
    ],
  };

  /// Standardized scoliosis clinical metrics displayed on the spinal sheet.
  static const List<ScoliosisMetricSpec> scoliosisMetrics =
      <ScoliosisMetricSpec>[
        ScoliosisMetricSpec(
          code: 'scol_cobb_primary',
          label: 'Primary Cobb angle (°)',
          unit: 'deg',
          type: MeasurementType.angle,
          method: MeasurementMethod.goniometer,
          isAngle: true,
        ),
        ScoliosisMetricSpec(
          code: 'scol_cobb_secondary',
          label: 'Secondary Cobb angle (°)',
          unit: 'deg',
          type: MeasurementType.angle,
          method: MeasurementMethod.goniometer,
          isAngle: true,
        ),
        ScoliosisMetricSpec(
          code: 'scol_atr',
          label: 'ATR / Scoliometer (°)',
          unit: 'deg',
          type: MeasurementType.angle,
          method: MeasurementMethod.goniometer,
          isAngle: true,
        ),
        ScoliosisMetricSpec(
          code: 'scol_c7_shift',
          label: 'C7 coronal shift (mm)',
          unit: 'mm',
          type: MeasurementType.linearLength,
          method: MeasurementMethod.manualEntry,
          isAngle: false,
        ),
        ScoliosisMetricSpec(
          code: 'scol_kyphosis',
          label: 'Thoracic kyphosis (°)',
          unit: 'deg',
          type: MeasurementType.angle,
          method: MeasurementMethod.goniometer,
          isAngle: true,
        ),
        ScoliosisMetricSpec(
          code: 'scol_risser',
          label: 'Risser sign (0-5)',
          unit: 'score',
          type: MeasurementType.manualNumeric,
          method: MeasurementMethod.manualEntry,
          isAngle: false,
        ),
      ];
}

/// Axial/transverse cross-section measurement levels for spinal orthoses & scoliosis.
enum TransverseSpinalLevel {
  axillaChest('axilla_chest', 'Axilla / Chest', hasRibs: true, isPelvic: false),
  xiphoid('xiphoid', 'Xiphoid', hasRibs: true, isPelvic: false),
  waist('waist', 'Waist', hasRibs: false, isPelvic: false),
  pelvisTrochanter(
    'pelvis_trochanter',
    'Pelvis / Trochanter',
    hasRibs: false,
    isPelvic: true,
  );

  const TransverseSpinalLevel(
    this.value,
    this.label, {
    required this.hasRibs,
    required this.isPelvic,
  });

  final String value;
  final String label;
  final bool hasRibs;
  final bool isPelvic;

  String get circumferenceName => 'Spine $label Circumference';
  String get mlName => 'Spine $label ML';
  String get apName => 'Spine $label AP';
}

/// Spec for a scoliosis clinical assessment parameter (Cobb, ATR, Risser, etc.).
class ScoliosisMetricSpec {
  const ScoliosisMetricSpec({
    required this.code,
    required this.label,
    required this.unit,
    required this.type,
    required this.method,
    required this.isAngle,
  });

  final String code;
  final String label;
  final String unit;
  final MeasurementType type;
  final MeasurementMethod method;
  final bool isAngle;
}

/// Configurable spacing between circumferential wireframe stations.
enum StationStepPreset {
  oneInch('1 in', 1.0, 'in', '"'),
  twoCm('2 cm', 2.0, 'cm', ' cm'),
  twoPointFiveCm('2.5 cm', 2.5, 'cm', ' cm');

  const StationStepPreset(this.label, this.stepValue, this.unit, this.suffix);
  final String label;
  final double stepValue;
  final String unit;
  final String suffix;
}

/// Single circumferential measurement station along the wireframe diagram.
class CircumferenceStationSpec {
  const CircumferenceStationSpec({
    required this.index,
    required this.offsetLabel,
    required this.measurementName,
    required this.normalizedX,
    this.isOrigin = false,
  });

  final int index;
  final String offsetLabel;
  final String measurementName;

  /// Position along the horizontal limb wireframe from proximal (0) to distal (1).
  final double normalizedX;
  final bool isOrigin;
}

/// Generates circumferential stations:
/// - **Prosthetic families** (BK/AK/Upper Limb Prosthetic): exact 1"/2cm/2.5cm offsets
/// - **Orthotic families** (AFO/KO/KAFO/HKAFO/Upper Limb Orthotic): clinically named
///   anatomical landmarks (falling back to step offsets for extra levels).
List<CircumferenceStationSpec> buildCircumferenceStations({
  required DiagramFamily family,
  required StationStepPreset step,
  int count = 7,
}) {
  final int safeCount = count.clamp(4, 12);
  final List<String> namedLandmarks =
      family.isOrthotic && !family.isTransverseSpinal
          ? family.defaultStationLabels
          : const <String>[];

  return List<CircumferenceStationSpec>.generate(safeCount, (int i) {
    final double dist = i * step.stepValue;
    final String formatted =
        dist == dist.roundToDouble()
            ? dist.toInt().toString()
            : dist.toStringAsFixed(1);
    final String shortTag;
    final String measurementName;
    if (i < namedLandmarks.length) {
      shortTag = namedLandmarks[i];
      measurementName = '${family.shortLabel} Circ @ $shortTag';
    } else {
      final String offsetLabel =
          i == 0
              ? '0${step.suffix} (${family.originLandmarkLabel})'
              : '$formatted${step.suffix}';
      shortTag = i == 0 ? '0${step.suffix}' : '$formatted${step.suffix}';
      measurementName = '${family.shortLabel} Circ @ $offsetLabel';
    }
    // Place stations right-to-left (proximal on right, distal on left).
    final double t = safeCount == 1 ? 0.5 : i / (safeCount - 1);
    final double normalizedX = 0.88 - (t * 0.78);
    return CircumferenceStationSpec(
      index: i,
      offsetLabel: shortTag,
      measurementName: measurementName,
      normalizedX: normalizedX,
      isOrigin: i == 0,
    );
  });
}

/// Spec for a single AP/ML calliper diameter or angle pill input.
class DiagramDiameterSpec {
  const DiagramDiameterSpec({
    required this.code,
    required this.label,
    required this.type,
    required this.method,
    this.unitOverride,
  });

  final String code;
  final String label;
  final MeasurementType type;
  final MeasurementMethod method;
  final String? unitOverride;
}

/// Background outline options for the clinic paper sketchpad.
enum SketchBackgroundTemplate {
  blank('blank', 'Blank paper'),
  bkLimb('bk_limb', 'BK limb outline'),
  akLimb('ak_limb', 'AK limb outline'),
  lowerLimbBilateral('ll_bilateral', 'Sound vs affected'),
  afoFoot('afo_foot', 'AFO / foot'),
  upperLimb('upper_limb', 'Upper limb'),
  spine('spine', 'Spine / trunk');

  const SketchBackgroundTemplate(this.value, this.label);
  final String value;
  final String label;

  static SketchBackgroundTemplate fromValue(String raw) {
    return SketchBackgroundTemplate.values.firstWhere(
      (t) => t.value == raw,
      orElse: () => SketchBackgroundTemplate.bkLimb,
    );
  }
}

/// Freehand drawing tools matching quick paper clinic diagramming.
enum SketchTool {
  pen('pen', 'Pen'),
  dimensionLine('dimension_line', 'Length arrow'),
  circumferenceRing('circumference_ring', 'Circ. ring'),
  labelPin('label_pin', 'Label'),
  eraser('eraser', 'Eraser');

  const SketchTool(this.value, this.label);
  final String value;
  final String label;
}

/// Single normalized `[0, 1]` stroke or marker inside a clinic sketch.
class SketchStroke {
  const SketchStroke({
    required this.id,
    required this.tool,
    required this.colorValue,
    required this.strokeWidth,
    required this.points,
    this.text,
  });

  final String id;
  final String tool;
  final int colorValue;
  final double strokeWidth;
  final List<List<double>> points; // [[x, y], ...] normalized [0..1]
  final String? text;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'tool': tool,
    'colorValue': colorValue,
    'strokeWidth': strokeWidth,
    'points': points,
    if (text != null && text!.isNotEmpty) 'text': text,
  };

  factory SketchStroke.fromJson(Map<String, Object?> json) {
    final List<Object?> rawPts =
        (json['points'] as List<Object?>?) ?? const <Object?>[];
    return SketchStroke(
      id: (json['id'] as String?) ?? '',
      tool: (json['tool'] as String?) ?? 'pen',
      colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF0F172A,
      strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 2.4,
      points:
          rawPts
              .whereType<List<Object?>>()
              .map(
                (List<Object?> pair) => <double>[
                  (pair.isNotEmpty ? (pair[0] as num).toDouble() : 0.0),
                  (pair.length > 1 ? (pair[1] as num).toDouble() : 0.0),
                ],
              )
              .toList(),
      text: json['text'] as String?,
    );
  }
}

/// Separate clinic paper diagram pages matching real clinical paper sketching:
/// longitudinal, sound side, circumference, and free socket notes.
enum SketchSheetTab {
  circumference(
    'circumference',
    'Circumference',
    SketchBackgroundTemplate.bkLimb,
  ),
  longitudinal(
    'longitudinal',
    'Longitudinal',
    SketchBackgroundTemplate.lowerLimbBilateral,
  ),
  soundSide(
    'sound_side',
    'Sound side',
    SketchBackgroundTemplate.lowerLimbBilateral,
  ),
  freeSocket('free_socket', 'Free / socket', SketchBackgroundTemplate.blank);

  const SketchSheetTab(this.id, this.label, this.defaultTemplate);
  final String id;
  final String label;
  final SketchBackgroundTemplate defaultTemplate;

  static SketchSheetTab fromId(String raw) {
    return SketchSheetTab.values.firstWhere(
      (t) => t.id == raw,
      orElse: () => SketchSheetTab.circumference,
    );
  }
}

/// One page inside a multi-sheet rough clinical diagram notebook.
class ClinicalSketchSheet {
  const ClinicalSketchSheet({
    required this.sheetId,
    required this.label,
    required this.template,
    required this.strokes,
  });

  final String sheetId;
  final String label;
  final SketchBackgroundTemplate template;
  final List<SketchStroke> strokes;

  Map<String, Object?> toJson() => <String, Object?>{
    'sheetId': sheetId,
    'label': label,
    'template': template.value,
    'strokes': strokes.map((s) => s.toJson()).toList(),
  };

  factory ClinicalSketchSheet.fromJson(Map<String, Object?> json) {
    final String id = (json['sheetId'] as String?) ?? 'circumference';
    final SketchSheetTab tab = SketchSheetTab.fromId(id);
    final List<Object?> rawStrokes =
        (json['strokes'] as List<Object?>?) ?? const <Object?>[];
    return ClinicalSketchSheet(
      sheetId: id,
      label: (json['label'] as String?) ?? tab.label,
      template: SketchBackgroundTemplate.fromValue(
        (json['template'] as String?) ?? tab.defaultTemplate.value,
      ),
      strokes:
          rawStrokes
              .whereType<Map<String, Object?>>()
              .map(SketchStroke.fromJson)
              .toList(),
    );
  }
}

/// Serializable document persisted into `anatomical_annotations` (`clinical_sketch`).
///
/// Supports both legacy single-sheet payloads (`template` + `strokes`) and
/// multi-sheet clinic notebooks (`sheets`: Circumference, Longitudinal, Sound side,
/// Free / socket) seamlessly.
class ClinicalSketchDoc {
  const ClinicalSketchDoc({
    required this.template,
    required this.strokes,
    this.title = 'Clinic rough diagram',
    this.sheets = const <ClinicalSketchSheet>[],
  });

  final SketchBackgroundTemplate template;
  final List<SketchStroke> strokes;
  final String title;
  final List<ClinicalSketchSheet> sheets;

  /// Total stroke/pin mark count across all notebook sheets.
  int get totalMarkCount {
    if (sheets.isNotEmpty) {
      int sum = 0;
      for (final ClinicalSketchSheet sh in sheets) {
        sum += sh.strokes.length;
      }
      return sum;
    }
    return strokes.length;
  }

  /// Returns every non-empty sheet for PDF export or summary previews.
  List<ClinicalSketchSheet> get nonEmptySheets {
    if (sheets.isNotEmpty) {
      return sheets.where((s) => s.strokes.isNotEmpty).toList();
    }
    if (strokes.isEmpty) return const <ClinicalSketchSheet>[];
    return <ClinicalSketchSheet>[
      ClinicalSketchSheet(
        sheetId: 'circumference',
        label: title,
        template: template,
        strokes: strokes,
      ),
    ];
  }

  /// Resolves the strokes & template for a given [tab].
  ClinicalSketchSheet sheetFor(SketchSheetTab tab) {
    for (final ClinicalSketchSheet sh in sheets) {
      if (sh.sheetId == tab.id) return sh;
    }
    if (sheets.isEmpty && tab == SketchSheetTab.circumference) {
      return ClinicalSketchSheet(
        sheetId: tab.id,
        label: tab.label,
        template: template,
        strokes: strokes,
      );
    }
    return ClinicalSketchSheet(
      sheetId: tab.id,
      label: tab.label,
      template: tab.defaultTemplate,
      strokes: const <SketchStroke>[],
    );
  }

  String toJsonString() => jsonEncode(<String, Object?>{
    'template': template.value,
    'title': title,
    'strokes': strokes.map((s) => s.toJson()).toList(),
    if (sheets.isNotEmpty) 'sheets': sheets.map((s) => s.toJson()).toList(),
  });

  factory ClinicalSketchDoc.fromJsonString(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        final List<Object?> rawStrokes =
            (decoded['strokes'] as List<Object?>?) ?? const <Object?>[];
        final List<Object?> rawSheets =
            (decoded['sheets'] as List<Object?>?) ?? const <Object?>[];
        return ClinicalSketchDoc(
          template: SketchBackgroundTemplate.fromValue(
            (decoded['template'] as String?) ?? 'bk_limb',
          ),
          title: (decoded['title'] as String?) ?? 'Clinic rough diagram',
          strokes:
              rawStrokes
                  .whereType<Map<String, Object?>>()
                  .map(SketchStroke.fromJson)
                  .toList(),
          sheets:
              rawSheets
                  .whereType<Map<String, Object?>>()
                  .map(ClinicalSketchSheet.fromJson)
                  .toList(),
        );
      }
    } catch (_) {
      // Safe fallback for malformed JSON
    }
    return const ClinicalSketchDoc(
      template: SketchBackgroundTemplate.bkLimb,
      strokes: <SketchStroke>[],
    );
  }
}

import '../domain/anatomy_models.dart';

/// Organic multi-slice anatomical soft-tissue segment in standardized 3D model space.
class AnatomySegment {
  const AnatomySegment({
    required this.name,
    required this.start,
    required this.end,
    required this.radiusStart,
    required this.radiusEnd,
    this.radiusZStart,
    this.radiusZEnd,
    this.midBulge = 1.0,
    this.midBulgeT = 0.45,
    this.side = 'midline', // left | right | midline
    this.colorValue = 0xFFCBD5E1,
  });

  final String name;
  final Vec3 start;
  final Vec3 end;
  final double radiusStart;
  final double radiusEnd;
  final double? radiusZStart;
  final double? radiusZEnd;
  final double midBulge;
  final double midBulgeT;
  final String side;
  final int colorValue;

  double get effRadiusZStart => radiusZStart ?? radiusStart;
  double get effRadiusZEnd => radiusZEnd ?? radiusEnd;
}

/// Osteological bone archetype for procedural 3D sculptural rendering.
enum AnatomyBoneKind {
  longBone,
  pelvisWing,
  patella,
  vertebra,
  rib,
  cranium,
  tarsal,
  carpal,
}

/// Procedural 3D osteological bone element rendered inside the anatomical envelope.
class AnatomyBone3d {
  const AnatomyBone3d({
    required this.name,
    required this.start,
    required this.end,
    required this.shaftRadius,
    this.proximalRadius,
    this.distalRadius,
    this.side = 'midline', // left | right | midline
    this.kind = AnatomyBoneKind.longBone,
    this.curveOffset = const Vec3(0, 0, 0),
    this.bilobedDistal = false,
    this.bilobedProximal = false,
  });

  final String name;
  final Vec3 start;
  final Vec3 end;
  final double shaftRadius;
  final double? proximalRadius;
  final double? distalRadius;
  final String side;
  final AnatomyBoneKind kind;
  final Vec3 curveOffset;
  final bool bilobedDistal;
  final bool bilobedProximal;

  double get effProximalRadius => proximalRadius ?? shaftRadius * 1.45;
  double get effDistalRadius => distalRadius ?? shaftRadius * 1.45;
}

/// Pure CC0 procedural 3D soft-tissue meshes and articulated osteological bone
/// skeletons for all 8 anatomical models.
class ProceduralAnatomyMesh {
  ProceduralAnatomyMesh._();

  static List<AnatomySegment> segmentsFor(
    AnatomyModelId model, {
    AnatomyLevelFilter levelFilter = AnatomyLevelFilter.full,
  }) {
    final List<AnatomySegment> raw = switch (model) {
      AnatomyModelId.fullBody => _fullBodySegments,
      AnatomyModelId.lowerLimb => _lowerLimbSegments,
      AnatomyModelId.upperLimb => _upperLimbSegments,
      AnatomyModelId.foot => _footSegments,
      AnatomyModelId.hand => _handSegments,
      AnatomyModelId.spine => _spineSegments,
      AnatomyModelId.pelvis => _pelvisSegments,
      AnatomyModelId.paediatric => _paediatricSegments,
    };
    if (levelFilter == AnatomyLevelFilter.full) return raw;

    if (model == AnatomyModelId.upperLimb) {
      switch (levelFilter) {
        case AnatomyLevelFilter.aboveElbow:
        case AnatomyLevelFilter.elbowDisart:
          final double frac =
              levelFilter == AnatomyLevelFilter.aboveElbow ? 0.72 : 1.0;
          return raw
              .where(
                (s) =>
                    s.name == 'Shoulder & deltoid' ||
                    s.name == 'Biceps / upper arm',
              )
              .map(
                (s) =>
                    s.name == 'Biceps / upper arm' && frac < 1.0
                        ? _truncateSegment(s, frac)
                        : s,
              )
              .toList();
        case AnatomyLevelFilter.belowElbow:
        case AnatomyLevelFilter.wristDisart:
          final double frac =
              levelFilter == AnatomyLevelFilter.belowElbow ? 0.58 : 1.0;
          return raw
              .where(
                (s) =>
                    s.name == 'Shoulder & deltoid' ||
                    s.name == 'Biceps / upper arm' ||
                    s.name == 'Elbow' ||
                    s.name == 'Forearm / brachioradialis',
              )
              .map(
                (s) =>
                    s.name == 'Forearm / brachioradialis' && frac < 1.0
                        ? _truncateSegment(s, frac)
                        : s,
              )
              .toList();
        default:
          return raw;
      }
    }

    if (model == AnatomyModelId.lowerLimb) {
      switch (levelFilter) {
        case AnatomyLevelFilter.aboveKnee:
        case AnatomyLevelFilter.kneeDisart:
          final double frac =
              levelFilter == AnatomyLevelFilter.aboveKnee ? 0.74 : 1.0;
          return raw
              .where(
                (s) => s.name == 'Pelvic base' || s.name == 'Proximal thigh',
              )
              .map(
                (s) =>
                    s.name == 'Proximal thigh' && frac < 1.0
                        ? _truncateSegment(s, frac)
                        : s,
              )
              .toList();
        case AnatomyLevelFilter.belowKnee:
        case AnatomyLevelFilter.symes:
          final double frac =
              levelFilter == AnatomyLevelFilter.belowKnee ? 0.54 : 1.0;
          return raw
              .where((s) => s.name != 'Foot')
              .map(
                (s) =>
                    s.name == 'Tibia / gastrocnemius' && frac < 1.0
                        ? _truncateSegment(s, frac)
                        : s,
              )
              .toList();
        default:
          return raw;
      }
    }
    return raw;
  }

  static List<AnatomyBone3d> bonesFor(
    AnatomyModelId model, {
    AnatomyLevelFilter levelFilter = AnatomyLevelFilter.full,
  }) {
    final List<AnatomyBone3d> raw = switch (model) {
      AnatomyModelId.fullBody => _fullBodyBones,
      AnatomyModelId.lowerLimb => _lowerLimbBones,
      AnatomyModelId.upperLimb => _upperLimbBones,
      AnatomyModelId.foot => _footBones,
      AnatomyModelId.hand => _handBones,
      AnatomyModelId.spine => _spineBones,
      AnatomyModelId.pelvis => _pelvisBones,
      AnatomyModelId.paediatric => _paediatricBones,
    };
    if (levelFilter == AnatomyLevelFilter.full) return raw;

    if (model == AnatomyModelId.upperLimb) {
      switch (levelFilter) {
        case AnatomyLevelFilter.aboveElbow:
        case AnatomyLevelFilter.elbowDisart:
          final bool trunc = levelFilter == AnatomyLevelFilter.aboveElbow;
          return raw
              .where(
                (b) =>
                    b.name == 'Scapula blade' ||
                    b.name == 'Clavicle' ||
                    b.name == 'Humerus',
              )
              .map(
                (b) =>
                    b.name == 'Humerus' && trunc ? _truncateBone(b, 0.72) : b,
              )
              .toList();
        case AnatomyLevelFilter.belowElbow:
        case AnatomyLevelFilter.wristDisart:
          final bool trunc = levelFilter == AnatomyLevelFilter.belowElbow;
          return raw
              .where(
                (b) =>
                    b.name == 'Scapula blade' ||
                    b.name == 'Clavicle' ||
                    b.name == 'Humerus' ||
                    b.name == 'Ulna' ||
                    b.name == 'Radius',
              )
              .map(
                (b) =>
                    (b.name == 'Ulna' || b.name == 'Radius') && trunc
                        ? _truncateBone(b, 0.56)
                        : b,
              )
              .toList();
        default:
          return raw;
      }
    }

    if (model == AnatomyModelId.lowerLimb) {
      switch (levelFilter) {
        case AnatomyLevelFilter.aboveKnee:
        case AnatomyLevelFilter.kneeDisart:
          final bool trunc = levelFilter == AnatomyLevelFilter.aboveKnee;
          return raw
              .where(
                (b) =>
                    b.name == 'Hemipelvis wing' ||
                    b.name == 'Femoral neck' ||
                    b.name == 'Femur',
              )
              .map(
                (b) => b.name == 'Femur' && trunc ? _truncateBone(b, 0.74) : b,
              )
              .toList();
        case AnatomyLevelFilter.belowKnee:
        case AnatomyLevelFilter.symes:
          final bool trunc = levelFilter == AnatomyLevelFilter.belowKnee;
          return raw
              .where(
                (b) =>
                    b.name != 'Calcaneus & talus' &&
                    b.name != 'Metatarsal arch',
              )
              .map(
                (b) =>
                    (b.name == 'Tibia' || b.name == 'Fibula') && trunc
                        ? _truncateBone(b, 0.54)
                        : b,
              )
              .toList();
        default:
          return raw;
      }
    }
    return raw;
  }

  static AnatomySegment _truncateSegment(AnatomySegment s, double t) {
    return AnatomySegment(
      name: s.name,
      start: s.start,
      end: Vec3(
        s.start.x + (s.end.x - s.start.x) * t,
        s.start.y + (s.end.y - s.start.y) * t,
        s.start.z + (s.end.z - s.start.z) * t,
      ),
      radiusStart: s.radiusStart,
      radiusEnd: s.radiusStart + (s.radiusEnd - s.radiusStart) * t,
      radiusZStart: s.radiusZStart,
      radiusZEnd:
          s.radiusZStart == null
              ? null
              : s.radiusZStart! + (s.effRadiusZEnd - s.radiusZStart!) * t,
      midBulge: s.midBulge,
      midBulgeT: s.midBulgeT,
      side: s.side,
      colorValue: s.colorValue,
    );
  }

  static AnatomyBone3d _truncateBone(AnatomyBone3d b, double t) {
    return AnatomyBone3d(
      name: b.name,
      start: b.start,
      end: Vec3(
        b.start.x + (b.end.x - b.start.x) * t,
        b.start.y + (b.end.y - b.start.y) * t,
        b.start.z + (b.end.z - b.start.z) * t,
      ),
      shaftRadius: b.shaftRadius,
      proximalRadius: b.proximalRadius,
      distalRadius: b.shaftRadius * 1.05,
      side: b.side,
      kind: b.kind,
      curveOffset: Vec3(
        b.curveOffset.x * t,
        b.curveOffset.y * t,
        b.curveOffset.z * t,
      ),
      bilobedDistal: false,
      bilobedProximal: b.bilobedProximal,
    );
  }

  // ---------------------------------------------------------------------------
  // Soft-tissue sculpted segments (anisotropic ellipses + natural muscle bulge)
  // ---------------------------------------------------------------------------

  static const List<AnatomySegment> _fullBodySegments = <AnatomySegment>[
    AnatomySegment(
      name: 'Head',
      start: Vec3(0, 0.91, 0),
      end: Vec3(0, 0.72, 0.01),
      radiusStart: 0.095,
      radiusEnd: 0.072,
      radiusZStart: 0.115,
      radiusZEnd: 0.090,
      midBulge: 1.18,
      midBulgeT: 0.42,
      colorValue: 0xFFE2E8F0,
    ),
    AnatomySegment(
      name: 'Neck',
      start: Vec3(0, 0.72, 0),
      end: Vec3(0, 0.61, 0),
      radiusStart: 0.056,
      radiusEnd: 0.072,
      radiusZStart: 0.056,
      radiusZEnd: 0.070,
    ),
    AnatomySegment(
      name: 'Thorax',
      start: Vec3(0, 0.60, 0),
      end: Vec3(0, 0.25, 0),
      radiusStart: 0.205,
      radiusEnd: 0.145,
      radiusZStart: 0.135,
      radiusZEnd: 0.112,
      midBulge: 1.07,
      midBulgeT: 0.30,
      colorValue: 0xFFCBD5E1,
    ),
    AnatomySegment(
      name: 'Abdomen & Pelvis',
      start: Vec3(0, 0.25, 0),
      end: Vec3(0, -0.02, 0),
      radiusStart: 0.145,
      radiusEnd: 0.185,
      radiusZStart: 0.112,
      radiusZEnd: 0.128,
      midBulge: 0.96,
      midBulgeT: 0.36,
      colorValue: 0xFF94A3B8,
    ),
    // Right arm
    AnatomySegment(
      name: 'Upper arm (R)',
      start: Vec3(0.24, 0.56, 0),
      end: Vec3(0.31, 0.22, 0),
      radiusStart: 0.068,
      radiusEnd: 0.052,
      midBulge: 1.12,
      midBulgeT: 0.38,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Forearm (R)',
      start: Vec3(0.31, 0.22, 0),
      end: Vec3(0.35, -0.08, 0.04),
      radiusStart: 0.052,
      radiusEnd: 0.032,
      midBulge: 1.16,
      midBulgeT: 0.30,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Hand (R)',
      start: Vec3(0.35, -0.08, 0.04),
      end: Vec3(0.36, -0.22, 0.05),
      radiusStart: 0.040,
      radiusEnd: 0.026,
      radiusZStart: 0.018,
      radiusZEnd: 0.012,
      side: 'right',
    ),
    // Left arm
    AnatomySegment(
      name: 'Upper arm (L)',
      start: Vec3(-0.24, 0.56, 0),
      end: Vec3(-0.31, 0.22, 0),
      radiusStart: 0.068,
      radiusEnd: 0.052,
      midBulge: 1.12,
      midBulgeT: 0.38,
      side: 'left',
    ),
    AnatomySegment(
      name: 'Forearm (L)',
      start: Vec3(-0.31, 0.22, 0),
      end: Vec3(-0.35, -0.08, 0.04),
      radiusStart: 0.052,
      radiusEnd: 0.032,
      midBulge: 1.16,
      midBulgeT: 0.30,
      side: 'left',
    ),
    AnatomySegment(
      name: 'Hand (L)',
      start: Vec3(-0.35, -0.08, 0.04),
      end: Vec3(-0.36, -0.22, 0.05),
      radiusStart: 0.040,
      radiusEnd: 0.026,
      radiusZStart: 0.018,
      radiusZEnd: 0.012,
      side: 'left',
    ),
    // Right leg
    AnatomySegment(
      name: 'Thigh (R)',
      start: Vec3(0.115, 0.0, 0),
      end: Vec3(0.11, -0.40, 0.01),
      radiusStart: 0.102,
      radiusEnd: 0.066,
      radiusZStart: 0.108,
      radiusZEnd: 0.072,
      midBulge: 1.10,
      midBulgeT: 0.35,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Shank (R)',
      start: Vec3(0.11, -0.40, 0.01),
      end: Vec3(0.11, -0.82, -0.01),
      radiusStart: 0.064,
      radiusEnd: 0.040,
      radiusZStart: 0.070,
      radiusZEnd: 0.046,
      midBulge: 1.24,
      midBulgeT: 0.32,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Foot (R)',
      start: Vec3(0.11, -0.85, -0.04),
      end: Vec3(0.11, -0.86, 0.18),
      radiusStart: 0.042,
      radiusEnd: 0.036,
      radiusZStart: 0.032,
      radiusZEnd: 0.020,
      side: 'right',
    ),
    // Left leg
    AnatomySegment(
      name: 'Thigh (L)',
      start: Vec3(-0.115, 0.0, 0),
      end: Vec3(-0.11, -0.40, 0.01),
      radiusStart: 0.102,
      radiusEnd: 0.066,
      radiusZStart: 0.108,
      radiusZEnd: 0.072,
      midBulge: 1.10,
      midBulgeT: 0.35,
      side: 'left',
    ),
    AnatomySegment(
      name: 'Shank (L)',
      start: Vec3(-0.11, -0.40, 0.01),
      end: Vec3(-0.11, -0.82, -0.01),
      radiusStart: 0.064,
      radiusEnd: 0.040,
      radiusZStart: 0.070,
      radiusZEnd: 0.046,
      midBulge: 1.24,
      midBulgeT: 0.32,
      side: 'left',
    ),
    AnatomySegment(
      name: 'Foot (L)',
      start: Vec3(-0.11, -0.85, -0.04),
      end: Vec3(-0.11, -0.86, 0.18),
      radiusStart: 0.042,
      radiusEnd: 0.036,
      radiusZStart: 0.032,
      radiusZEnd: 0.020,
      side: 'left',
    ),
  ];

  static const List<AnatomySegment> _lowerLimbSegments = <AnatomySegment>[
    AnatomySegment(
      name: 'Pelvic base',
      start: Vec3(-0.04, 0.80, 0),
      end: Vec3(0.24, 0.72, 0),
      radiusStart: 0.15,
      radiusEnd: 0.175,
      radiusZStart: 0.125,
      radiusZEnd: 0.145,
      colorValue: 0xFF94A3B8,
    ),
    AnatomySegment(
      name: 'Proximal thigh',
      start: Vec3(0.14, 0.72, 0),
      end: Vec3(0.14, 0.10, 0.02),
      radiusStart: 0.195,
      radiusEnd: 0.132,
      radiusZStart: 0.205,
      radiusZEnd: 0.145,
      midBulge: 1.09,
      midBulgeT: 0.34,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Knee joint',
      start: Vec3(0.14, 0.10, 0.02),
      end: Vec3(0.14, -0.05, 0.02),
      radiusStart: 0.132,
      radiusEnd: 0.122,
      radiusZStart: 0.142,
      radiusZEnd: 0.132,
      side: 'right',
      colorValue: 0xFFE2E8F0,
    ),
    AnatomySegment(
      name: 'Tibia / gastrocnemius',
      start: Vec3(0.14, -0.05, 0.02),
      end: Vec3(0.14, -0.73, -0.01),
      radiusStart: 0.122,
      radiusEnd: 0.078,
      radiusZStart: 0.130,
      radiusZEnd: 0.090,
      midBulge: 1.24,
      midBulgeT: 0.32,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Foot',
      start: Vec3(0.14, -0.78, -0.09),
      end: Vec3(0.14, -0.80, 0.32),
      radiusStart: 0.078,
      radiusEnd: 0.068,
      radiusZStart: 0.056,
      radiusZEnd: 0.036,
      side: 'right',
    ),
  ];

  static const List<AnatomySegment> _upperLimbSegments = <AnatomySegment>[
    AnatomySegment(
      name: 'Shoulder & deltoid',
      start: Vec3(-0.10, 0.72, 0),
      end: Vec3(0.16, 0.68, 0),
      radiusStart: 0.130,
      radiusEnd: 0.160,
      radiusZStart: 0.105,
      radiusZEnd: 0.128,
      midBulge: 1.12,
      midBulgeT: 0.62,
      colorValue: 0xFF94A3B8,
    ),
    AnatomySegment(
      name: 'Biceps / upper arm',
      start: Vec3(0.14, 0.66, 0),
      end: Vec3(0.15, 0.06, 0.01),
      radiusStart: 0.126,
      radiusEnd: 0.094,
      radiusZStart: 0.132,
      radiusZEnd: 0.096,
      midBulge: 1.18,
      midBulgeT: 0.42,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Elbow',
      start: Vec3(0.15, 0.06, 0.01),
      end: Vec3(0.16, -0.04, 0.01),
      radiusStart: 0.096,
      radiusEnd: 0.092,
      radiusZStart: 0.092,
      radiusZEnd: 0.088,
      side: 'right',
      colorValue: 0xFFE2E8F0,
    ),
    AnatomySegment(
      name: 'Forearm / brachioradialis',
      start: Vec3(0.16, -0.04, 0.01),
      end: Vec3(0.19, -0.56, 0.04),
      radiusStart: 0.094,
      radiusEnd: 0.056,
      radiusZStart: 0.086,
      radiusZEnd: 0.046,
      midBulge: 1.22,
      midBulgeT: 0.28,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Palm',
      start: Vec3(0.19, -0.56, 0.04),
      end: Vec3(0.20, -0.73, 0.06),
      radiusStart: 0.066,
      radiusEnd: 0.082,
      radiusZStart: 0.032,
      radiusZEnd: 0.024,
      side: 'right',
      colorValue: 0xFFE2E8F0,
    ),
    AnatomySegment(
      name: 'Thumb',
      start: Vec3(0.13, -0.60, 0.05),
      end: Vec3(0.05, -0.73, 0.10),
      radiusStart: 0.026,
      radiusEnd: 0.019,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Index finger',
      start: Vec3(0.145, -0.73, 0.06),
      end: Vec3(0.145, -0.89, 0.07),
      radiusStart: 0.018,
      radiusEnd: 0.013,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Middle finger',
      start: Vec3(0.185, -0.74, 0.06),
      end: Vec3(0.19, -0.92, 0.07),
      radiusStart: 0.019,
      radiusEnd: 0.013,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Ring finger',
      start: Vec3(0.225, -0.73, 0.06),
      end: Vec3(0.232, -0.89, 0.07),
      radiusStart: 0.018,
      radiusEnd: 0.012,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Little finger',
      start: Vec3(0.260, -0.71, 0.06),
      end: Vec3(0.272, -0.84, 0.065),
      radiusStart: 0.016,
      radiusEnd: 0.011,
      side: 'right',
    ),
  ];

  static const List<AnatomySegment> _footSegments = <AnatomySegment>[
    AnatomySegment(
      name: 'Distal tibia',
      start: Vec3(0, 0.68, -0.14),
      end: Vec3(0, 0.24, -0.12),
      radiusStart: 0.125,
      radiusEnd: 0.135,
      radiusZStart: 0.138,
      radiusZEnd: 0.148,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Calcaneus / hindfoot',
      start: Vec3(0, 0.12, -0.35),
      end: Vec3(0, 0.09, -0.04),
      radiusStart: 0.120,
      radiusEnd: 0.140,
      radiusZStart: 0.108,
      radiusZEnd: 0.128,
      side: 'right',
      colorValue: 0xFFE2E8F0,
    ),
    AnatomySegment(
      name: 'Midfoot arch',
      start: Vec3(0, 0.09, -0.04),
      end: Vec3(0, 0.06, 0.22),
      radiusStart: 0.140,
      radiusEnd: 0.168,
      radiusZStart: 0.118,
      radiusZEnd: 0.088,
      midBulge: 1.06,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Forefoot / toes',
      start: Vec3(0, 0.06, 0.22),
      end: Vec3(0, 0.04, 0.45),
      radiusStart: 0.168,
      radiusEnd: 0.130,
      radiusZStart: 0.080,
      radiusZEnd: 0.046,
      side: 'right',
    ),
  ];

  static const List<AnatomySegment> _handSegments = <AnatomySegment>[
    AnatomySegment(
      name: 'Distal forearm',
      start: Vec3(0, -0.78, 0),
      end: Vec3(0, -0.40, 0),
      radiusStart: 0.132,
      radiusEnd: 0.142,
      radiusZStart: 0.088,
      radiusZEnd: 0.082,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Palm / metacarpals',
      start: Vec3(0, -0.40, 0),
      end: Vec3(0, 0.07, 0),
      radiusStart: 0.162,
      radiusEnd: 0.212,
      radiusZStart: 0.068,
      radiusZEnd: 0.056,
      side: 'right',
      colorValue: 0xFFE2E8F0,
    ),
    AnatomySegment(
      name: 'Thumb',
      start: Vec3(-0.20, -0.24, 0.04),
      end: Vec3(-0.42, 0.06, 0.12),
      radiusStart: 0.062,
      radiusEnd: 0.044,
      midBulge: 1.08,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Index',
      start: Vec3(-0.14, 0.06, 0),
      end: Vec3(-0.16, 0.56, 0),
      radiusStart: 0.046,
      radiusEnd: 0.032,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Middle',
      start: Vec3(-0.02, 0.08, 0),
      end: Vec3(-0.02, 0.64, 0),
      radiusStart: 0.048,
      radiusEnd: 0.033,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Ring',
      start: Vec3(0.10, 0.06, 0),
      end: Vec3(0.12, 0.56, 0),
      radiusStart: 0.044,
      radiusEnd: 0.031,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Little',
      start: Vec3(0.20, 0.02, 0),
      end: Vec3(0.24, 0.42, 0),
      radiusStart: 0.038,
      radiusEnd: 0.028,
      side: 'right',
    ),
  ];

  static const List<AnatomySegment> _spineSegments = <AnatomySegment>[
    AnatomySegment(
      name: 'Cervical',
      start: Vec3(0, 0.80, -0.02),
      end: Vec3(0, 0.58, -0.08),
      radiusStart: 0.078,
      radiusEnd: 0.095,
      radiusZStart: 0.076,
      radiusZEnd: 0.090,
      colorValue: 0xFFE2E8F0,
    ),
    AnatomySegment(
      name: 'Thoracic ribcage',
      start: Vec3(0, 0.58, -0.04),
      end: Vec3(0, 0.06, -0.02),
      radiusStart: 0.255,
      radiusEnd: 0.210,
      radiusZStart: 0.165,
      radiusZEnd: 0.148,
      midBulge: 1.08,
      midBulgeT: 0.32,
      colorValue: 0xFFCBD5E1,
    ),
    AnatomySegment(
      name: 'Lumbar trunk',
      start: Vec3(0, 0.06, -0.02),
      end: Vec3(0, -0.34, 0.0),
      radiusStart: 0.205,
      radiusEnd: 0.225,
      radiusZStart: 0.142,
      radiusZEnd: 0.155,
      midBulge: 0.94,
      midBulgeT: 0.42,
    ),
    AnatomySegment(
      name: 'Sacrum / pelvis',
      start: Vec3(0, -0.34, 0.0),
      end: Vec3(0, -0.62, -0.02),
      radiusStart: 0.245,
      radiusEnd: 0.195,
      radiusZStart: 0.162,
      radiusZEnd: 0.135,
      colorValue: 0xFF94A3B8,
    ),
  ];

  static const List<AnatomySegment> _pelvisSegments = <AnatomySegment>[
    AnatomySegment(
      name: 'Iliac ring',
      start: Vec3(-0.34, 0.18, 0.0),
      end: Vec3(0.34, 0.18, 0.0),
      radiusStart: 0.145,
      radiusEnd: 0.145,
      radiusZStart: 0.115,
      radiusZEnd: 0.115,
      colorValue: 0xFFCBD5E1,
    ),
    AnatomySegment(
      name: 'Pelvic basin',
      start: Vec3(0, 0.14, 0),
      end: Vec3(0, -0.22, -0.02),
      radiusStart: 0.285,
      radiusEnd: 0.215,
      radiusZStart: 0.190,
      radiusZEnd: 0.155,
      colorValue: 0xFF94A3B8,
    ),
    AnatomySegment(
      name: 'Thigh (R)',
      start: Vec3(0.24, -0.14, 0.0),
      end: Vec3(0.26, -0.68, 0.0),
      radiusStart: 0.135,
      radiusEnd: 0.102,
      midBulge: 1.07,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Thigh (L)',
      start: Vec3(-0.24, -0.14, 0.0),
      end: Vec3(-0.26, -0.68, 0.0),
      radiusStart: 0.135,
      radiusEnd: 0.102,
      midBulge: 1.07,
      side: 'left',
    ),
  ];

  static const List<AnatomySegment> _paediatricSegments = <AnatomySegment>[
    AnatomySegment(
      name: 'Head (paediatric ratio)',
      start: Vec3(0, 0.87, 0),
      end: Vec3(0, 0.56, 0.01),
      radiusStart: 0.155,
      radiusEnd: 0.135,
      radiusZStart: 0.170,
      radiusZEnd: 0.145,
      midBulge: 1.12,
      colorValue: 0xFFE2E8F0,
    ),
    AnatomySegment(
      name: 'Torso',
      start: Vec3(0, 0.54, 0),
      end: Vec3(0, 0.06, 0),
      radiusStart: 0.185,
      radiusEnd: 0.168,
      radiusZStart: 0.132,
      radiusZEnd: 0.125,
      midBulge: 1.06,
    ),
    AnatomySegment(
      name: 'Arm (R)',
      start: Vec3(0.22, 0.48, 0),
      end: Vec3(0.30, 0.04, 0.04),
      radiusStart: 0.056,
      radiusEnd: 0.040,
      midBulge: 1.12,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Arm (L)',
      start: Vec3(-0.22, 0.48, 0),
      end: Vec3(-0.30, 0.04, 0.04),
      radiusStart: 0.056,
      radiusEnd: 0.040,
      midBulge: 1.12,
      side: 'left',
    ),
    AnatomySegment(
      name: 'Leg (R)',
      start: Vec3(0.11, 0.06, 0),
      end: Vec3(0.12, -0.72, 0.0),
      radiusStart: 0.088,
      radiusEnd: 0.052,
      midBulge: 1.14,
      midBulgeT: 0.62,
      side: 'right',
    ),
    AnatomySegment(
      name: 'Leg (L)',
      start: Vec3(-0.11, 0.06, 0),
      end: Vec3(-0.12, -0.72, 0.0),
      radiusStart: 0.088,
      radiusEnd: 0.052,
      midBulge: 1.14,
      midBulgeT: 0.62,
      side: 'left',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Articulated 3D osteological bone skeletons (all 8 models)
  // ---------------------------------------------------------------------------

  static const List<AnatomyBone3d> _fullBodyBones = <AnatomyBone3d>[
    AnatomyBone3d(
      name: 'Cranium',
      start: Vec3(0, 0.89, 0.0),
      end: Vec3(0, 0.74, 0.01),
      shaftRadius: 0.072,
      proximalRadius: 0.078,
      distalRadius: 0.052,
      kind: AnatomyBoneKind.cranium,
    ),
    AnatomyBone3d(
      name: 'Spine column',
      start: Vec3(0, 0.72, -0.02),
      end: Vec3(0, 0.08, -0.02),
      shaftRadius: 0.024,
      proximalRadius: 0.026,
      distalRadius: 0.036,
      kind: AnatomyBoneKind.vertebra,
      curveOffset: Vec3(0, 0, 0.025),
    ),
    AnatomyBone3d(
      name: 'Clavicle (R)',
      start: Vec3(0.02, 0.57, 0.04),
      end: Vec3(0.22, 0.55, 0.01),
      shaftRadius: 0.012,
      side: 'right',
      curveOffset: Vec3(0, 0.01, 0.03),
    ),
    AnatomyBone3d(
      name: 'Clavicle (L)',
      start: Vec3(-0.02, 0.57, 0.04),
      end: Vec3(-0.22, 0.55, 0.01),
      shaftRadius: 0.012,
      side: 'left',
      curveOffset: Vec3(0, 0.01, 0.03),
    ),
    AnatomyBone3d(
      name: 'Iliac wing (R)',
      start: Vec3(0.03, 0.12, -0.01),
      end: Vec3(0.16, 0.02, 0.01),
      shaftRadius: 0.045,
      side: 'right',
      kind: AnatomyBoneKind.pelvisWing,
    ),
    AnatomyBone3d(
      name: 'Iliac wing (L)',
      start: Vec3(-0.03, 0.12, -0.01),
      end: Vec3(-0.16, 0.02, 0.01),
      shaftRadius: 0.045,
      side: 'left',
      kind: AnatomyBoneKind.pelvisWing,
    ),
    // Right arm
    AnatomyBone3d(
      name: 'Humerus (R)',
      start: Vec3(0.23, 0.55, 0),
      end: Vec3(0.30, 0.22, 0),
      shaftRadius: 0.020,
      proximalRadius: 0.034,
      distalRadius: 0.032,
      side: 'right',
      bilobedDistal: true,
    ),
    AnatomyBone3d(
      name: 'Ulna (R)',
      start: Vec3(0.29, 0.21, -0.01),
      end: Vec3(0.34, -0.08, 0.03),
      shaftRadius: 0.012,
      proximalRadius: 0.022,
      distalRadius: 0.015,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Radius (R)',
      start: Vec3(0.32, 0.20, 0.01),
      end: Vec3(0.36, -0.08, 0.04),
      shaftRadius: 0.011,
      proximalRadius: 0.016,
      distalRadius: 0.020,
      side: 'right',
      curveOffset: Vec3(0.012, 0, 0),
    ),
    // Left arm
    AnatomyBone3d(
      name: 'Humerus (L)',
      start: Vec3(-0.23, 0.55, 0),
      end: Vec3(-0.30, 0.22, 0),
      shaftRadius: 0.020,
      proximalRadius: 0.034,
      distalRadius: 0.032,
      side: 'left',
      bilobedDistal: true,
    ),
    AnatomyBone3d(
      name: 'Ulna (L)',
      start: Vec3(-0.29, 0.21, -0.01),
      end: Vec3(-0.34, -0.08, 0.03),
      shaftRadius: 0.012,
      proximalRadius: 0.022,
      distalRadius: 0.015,
      side: 'left',
    ),
    AnatomyBone3d(
      name: 'Radius (L)',
      start: Vec3(-0.32, 0.20, 0.01),
      end: Vec3(-0.36, -0.08, 0.04),
      shaftRadius: 0.011,
      proximalRadius: 0.016,
      distalRadius: 0.020,
      side: 'left',
      curveOffset: Vec3(-0.012, 0, 0),
    ),
    // Right leg
    AnatomyBone3d(
      name: 'Femur (R)',
      start: Vec3(0.13, 0.0, 0),
      end: Vec3(0.11, -0.40, 0.01),
      shaftRadius: 0.024,
      proximalRadius: 0.042,
      distalRadius: 0.044,
      side: 'right',
      curveOffset: Vec3(0.015, 0, 0.015),
      bilobedDistal: true,
    ),
    AnatomyBone3d(
      name: 'Patella (R)',
      start: Vec3(0.11, -0.39, 0.048),
      end: Vec3(0.11, -0.42, 0.048),
      shaftRadius: 0.022,
      side: 'right',
      kind: AnatomyBoneKind.patella,
    ),
    AnatomyBone3d(
      name: 'Tibia (R)',
      start: Vec3(0.105, -0.42, 0.01),
      end: Vec3(0.105, -0.82, -0.01),
      shaftRadius: 0.020,
      proximalRadius: 0.038,
      distalRadius: 0.028,
      side: 'right',
      bilobedProximal: true,
    ),
    AnatomyBone3d(
      name: 'Fibula (R)',
      start: Vec3(0.138, -0.45, -0.01),
      end: Vec3(0.134, -0.83, -0.02),
      shaftRadius: 0.010,
      proximalRadius: 0.019,
      distalRadius: 0.017,
      side: 'right',
    ),
    // Left leg
    AnatomyBone3d(
      name: 'Femur (L)',
      start: Vec3(-0.13, 0.0, 0),
      end: Vec3(-0.11, -0.40, 0.01),
      shaftRadius: 0.024,
      proximalRadius: 0.042,
      distalRadius: 0.044,
      side: 'left',
      curveOffset: Vec3(-0.015, 0, 0.015),
      bilobedDistal: true,
    ),
    AnatomyBone3d(
      name: 'Patella (L)',
      start: Vec3(-0.11, -0.39, 0.048),
      end: Vec3(-0.11, -0.42, 0.048),
      shaftRadius: 0.022,
      side: 'left',
      kind: AnatomyBoneKind.patella,
    ),
    AnatomyBone3d(
      name: 'Tibia (L)',
      start: Vec3(-0.105, -0.42, 0.01),
      end: Vec3(-0.105, -0.82, -0.01),
      shaftRadius: 0.020,
      proximalRadius: 0.038,
      distalRadius: 0.028,
      side: 'left',
      bilobedProximal: true,
    ),
    AnatomyBone3d(
      name: 'Fibula (L)',
      start: Vec3(-0.138, -0.45, -0.01),
      end: Vec3(-0.134, -0.83, -0.02),
      shaftRadius: 0.010,
      proximalRadius: 0.019,
      distalRadius: 0.017,
      side: 'left',
    ),
  ];

  static const List<AnatomyBone3d> _lowerLimbBones = <AnatomyBone3d>[
    AnatomyBone3d(
      name: 'Hemipelvis wing',
      start: Vec3(-0.02, 0.84, 0),
      end: Vec3(0.24, 0.70, 0),
      shaftRadius: 0.085,
      side: 'right',
      kind: AnatomyBoneKind.pelvisWing,
    ),
    AnatomyBone3d(
      name: 'Femoral neck',
      start: Vec3(0.09, 0.71, 0),
      end: Vec3(0.20, 0.64, 0),
      shaftRadius: 0.032,
      proximalRadius: 0.056,
      distalRadius: 0.052,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Femur',
      start: Vec3(0.19, 0.66, 0),
      end: Vec3(0.14, 0.06, 0.02),
      shaftRadius: 0.042,
      proximalRadius: 0.066,
      distalRadius: 0.082,
      side: 'right',
      curveOffset: Vec3(0.02, 0, 0.03),
      bilobedDistal: true,
    ),
    AnatomyBone3d(
      name: 'Patella',
      start: Vec3(0.14, 0.08, 0.095),
      end: Vec3(0.14, 0.01, 0.095),
      shaftRadius: 0.042,
      side: 'right',
      kind: AnatomyBoneKind.patella,
    ),
    AnatomyBone3d(
      name: 'Tibia',
      start: Vec3(0.125, -0.02, 0.02),
      end: Vec3(0.125, -0.73, -0.01),
      shaftRadius: 0.038,
      proximalRadius: 0.072,
      distalRadius: 0.050,
      side: 'right',
      curveOffset: Vec3(-0.01, 0, 0.015),
      bilobedProximal: true,
    ),
    AnatomyBone3d(
      name: 'Fibula',
      start: Vec3(0.195, -0.08, -0.02),
      end: Vec3(0.188, -0.75, -0.03),
      shaftRadius: 0.016,
      proximalRadius: 0.032,
      distalRadius: 0.030,
      side: 'right',
      curveOffset: Vec3(0.01, 0, -0.008),
    ),
    AnatomyBone3d(
      name: 'Calcaneus & talus',
      start: Vec3(0.14, -0.77, -0.09),
      end: Vec3(0.14, -0.81, 0.06),
      shaftRadius: 0.044,
      side: 'right',
      kind: AnatomyBoneKind.tarsal,
    ),
    AnatomyBone3d(
      name: 'Metatarsal arch',
      start: Vec3(0.14, -0.80, 0.05),
      end: Vec3(0.14, -0.82, 0.28),
      shaftRadius: 0.034,
      proximalRadius: 0.042,
      distalRadius: 0.046,
      side: 'right',
      kind: AnatomyBoneKind.tarsal,
    ),
  ];

  static const List<AnatomyBone3d> _upperLimbBones = <AnatomyBone3d>[
    AnatomyBone3d(
      name: 'Scapula blade',
      start: Vec3(-0.08, 0.68, -0.06),
      end: Vec3(0.12, 0.56, -0.04),
      shaftRadius: 0.058,
      side: 'right',
      kind: AnatomyBoneKind.pelvisWing,
    ),
    AnatomyBone3d(
      name: 'Clavicle',
      start: Vec3(-0.08, 0.72, 0.06),
      end: Vec3(0.15, 0.69, 0.01),
      shaftRadius: 0.020,
      side: 'right',
      curveOffset: Vec3(0, 0.025, 0.05),
    ),
    AnatomyBone3d(
      name: 'Humerus',
      start: Vec3(0.14, 0.66, 0),
      end: Vec3(0.155, 0.04, 0.01),
      shaftRadius: 0.034,
      proximalRadius: 0.062,
      distalRadius: 0.060,
      side: 'right',
      curveOffset: Vec3(0.012, 0, 0.016),
      bilobedDistal: true,
    ),
    AnatomyBone3d(
      name: 'Ulna',
      start: Vec3(0.135, 0.02, -0.015),
      end: Vec3(0.168, -0.56, 0.03),
      shaftRadius: 0.019,
      proximalRadius: 0.038,
      distalRadius: 0.022,
      side: 'right',
      curveOffset: Vec3(-0.01, 0, -0.01),
    ),
    AnatomyBone3d(
      name: 'Radius',
      start: Vec3(0.188, 0.00, 0.015),
      end: Vec3(0.214, -0.56, 0.048),
      shaftRadius: 0.018,
      proximalRadius: 0.026,
      distalRadius: 0.034,
      side: 'right',
      curveOffset: Vec3(0.018, 0, 0.012),
    ),
    AnatomyBone3d(
      name: 'Carpal arch',
      start: Vec3(0.15, -0.58, 0.04),
      end: Vec3(0.24, -0.58, 0.04),
      shaftRadius: 0.026,
      side: 'right',
      kind: AnatomyBoneKind.carpal,
    ),
    AnatomyBone3d(
      name: 'Thumb ray',
      start: Vec3(0.14, -0.60, 0.05),
      end: Vec3(0.055, -0.72, 0.10),
      shaftRadius: 0.013,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Index ray',
      start: Vec3(0.15, -0.61, 0.05),
      end: Vec3(0.145, -0.88, 0.07),
      shaftRadius: 0.010,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Middle ray',
      start: Vec3(0.185, -0.61, 0.05),
      end: Vec3(0.19, -0.91, 0.07),
      shaftRadius: 0.011,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Ring ray',
      start: Vec3(0.22, -0.61, 0.05),
      end: Vec3(0.232, -0.88, 0.07),
      shaftRadius: 0.010,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Little ray',
      start: Vec3(0.25, -0.61, 0.05),
      end: Vec3(0.272, -0.83, 0.065),
      shaftRadius: 0.009,
      side: 'right',
    ),
  ];

  static const List<AnatomyBone3d> _footBones = <AnatomyBone3d>[
    AnatomyBone3d(
      name: 'Distal tibia',
      start: Vec3(-0.02, 0.68, -0.14),
      end: Vec3(-0.02, 0.22, -0.12),
      shaftRadius: 0.056,
      proximalRadius: 0.058,
      distalRadius: 0.082,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Distal fibula',
      start: Vec3(0.095, 0.66, -0.16),
      end: Vec3(0.095, 0.16, -0.14),
      shaftRadius: 0.024,
      proximalRadius: 0.028,
      distalRadius: 0.044,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Talus',
      start: Vec3(0, 0.16, -0.12),
      end: Vec3(0, 0.12, 0.02),
      shaftRadius: 0.062,
      side: 'right',
      kind: AnatomyBoneKind.tarsal,
    ),
    AnatomyBone3d(
      name: 'Calcaneus',
      start: Vec3(0, 0.08, -0.34),
      end: Vec3(0, 0.09, -0.06),
      shaftRadius: 0.066,
      side: 'right',
      kind: AnatomyBoneKind.tarsal,
    ),
    AnatomyBone3d(
      name: 'Ray 1 (Hallux)',
      start: Vec3(-0.09, 0.08, 0.00),
      end: Vec3(-0.10, 0.04, 0.43),
      shaftRadius: 0.024,
      proximalRadius: 0.032,
      distalRadius: 0.028,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Ray 2',
      start: Vec3(-0.04, 0.09, 0.00),
      end: Vec3(-0.04, 0.04, 0.44),
      shaftRadius: 0.018,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Ray 3',
      start: Vec3(0.01, 0.085, 0.00),
      end: Vec3(0.01, 0.04, 0.41),
      shaftRadius: 0.018,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Ray 4',
      start: Vec3(0.06, 0.075, 0.00),
      end: Vec3(0.07, 0.04, 0.37),
      shaftRadius: 0.017,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Ray 5',
      start: Vec3(0.11, 0.065, -0.02),
      end: Vec3(0.12, 0.04, 0.32),
      shaftRadius: 0.016,
      side: 'right',
    ),
  ];

  static const List<AnatomyBone3d> _handBones = <AnatomyBone3d>[
    AnatomyBone3d(
      name: 'Distal radius',
      start: Vec3(-0.055, -0.78, 0),
      end: Vec3(-0.055, -0.38, 0),
      shaftRadius: 0.042,
      proximalRadius: 0.040,
      distalRadius: 0.056,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Distal ulna',
      start: Vec3(0.058, -0.78, 0),
      end: Vec3(0.058, -0.39, 0),
      shaftRadius: 0.030,
      distalRadius: 0.040,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Carpal arch',
      start: Vec3(-0.10, -0.32, 0),
      end: Vec3(0.10, -0.32, 0),
      shaftRadius: 0.048,
      side: 'right',
      kind: AnatomyBoneKind.carpal,
    ),
    AnatomyBone3d(
      name: 'Thumb ray',
      start: Vec3(-0.14, -0.26, 0.03),
      end: Vec3(-0.40, 0.05, 0.12),
      shaftRadius: 0.024,
      proximalRadius: 0.034,
      distalRadius: 0.026,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Index ray',
      start: Vec3(-0.10, -0.24, 0),
      end: Vec3(-0.16, 0.54, 0),
      shaftRadius: 0.019,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Middle ray',
      start: Vec3(-0.02, -0.24, 0),
      end: Vec3(-0.02, 0.62, 0),
      shaftRadius: 0.020,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Ring ray',
      start: Vec3(0.06, -0.24, 0),
      end: Vec3(0.12, 0.54, 0),
      shaftRadius: 0.018,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Little ray',
      start: Vec3(0.13, -0.24, 0),
      end: Vec3(0.24, 0.40, 0),
      shaftRadius: 0.016,
      side: 'right',
    ),
  ];

  static final List<AnatomyBone3d> _spineBones = <AnatomyBone3d>[
    // 14 articulated S-curved vertebrae (C5 -> S1) with natural kyphosis/lordosis
    for (int i = 0; i < 14; i++) ...<AnatomyBone3d>[
      AnatomyBone3d(
        name: 'Vertebra ${i + 1}',
        start: Vec3(
          0,
          0.74 - i * 0.092,
          -0.06 + (i >= 3 && i <= 8 ? -0.028 : (i >= 10 ? 0.026 : 0.0)),
        ),
        end: Vec3(
          0,
          0.68 - i * 0.092,
          -0.06 + (i >= 3 && i <= 8 ? -0.028 : (i >= 10 ? 0.026 : 0.0)),
        ),
        shaftRadius: 0.036 + (i * 0.0024),
        kind: AnatomyBoneKind.vertebra,
      ),
      // Posterior spinous process projection
      AnatomyBone3d(
        name: 'Spinous ${i + 1}',
        start: Vec3(0, 0.71 - i * 0.092, -0.08),
        end: Vec3(0, 0.69 - i * 0.092, -0.135),
        shaftRadius: 0.011,
        kind: AnatomyBoneKind.rib,
      ),
    ],
    // 10 paired curved costal ribs enclosing axial ribcage cross-section
    for (int i = 0; i < 10; i++) ...<AnatomyBone3d>[
      AnatomyBone3d(
        name: 'Rib ${i + 1} (R)',
        start: Vec3(0.04, 0.56 - i * 0.056, -0.06),
        end: Vec3(0.04, 0.50 - i * 0.056, i > 7 ? 0.08 : 0.145),
        shaftRadius: 0.012,
        side: 'right',
        kind: AnatomyBoneKind.rib,
        curveOffset: Vec3(0.24 - (i > 6 ? (i - 6) * 0.025 : 0), -0.02, 0.03),
      ),
      AnatomyBone3d(
        name: 'Rib ${i + 1} (L)',
        start: Vec3(-0.04, 0.56 - i * 0.056, -0.06),
        end: Vec3(-0.04, 0.50 - i * 0.056, i > 7 ? 0.08 : 0.145),
        shaftRadius: 0.012,
        side: 'left',
        kind: AnatomyBoneKind.rib,
        curveOffset: Vec3(-0.24 + (i > 6 ? (i - 6) * 0.025 : 0), -0.02, 0.03),
      ),
    ],
    const AnatomyBone3d(
      name: 'Sternum',
      start: Vec3(0, 0.56, 0.145),
      end: Vec3(0, 0.14, 0.145),
      shaftRadius: 0.028,
      proximalRadius: 0.046,
      distalRadius: 0.020,
    ),
    const AnatomyBone3d(
      name: 'Sacrum',
      start: Vec3(0, -0.36, -0.05),
      end: Vec3(0, -0.56, -0.04),
      shaftRadius: 0.062,
      proximalRadius: 0.088,
      distalRadius: 0.036,
      kind: AnatomyBoneKind.vertebra,
    ),
    const AnatomyBone3d(
      name: 'Iliac crest (R)',
      start: Vec3(0.05, -0.40, -0.02),
      end: Vec3(0.26, -0.56, 0.03),
      shaftRadius: 0.075,
      side: 'right',
      kind: AnatomyBoneKind.pelvisWing,
    ),
    const AnatomyBone3d(
      name: 'Iliac crest (L)',
      start: Vec3(-0.05, -0.40, -0.02),
      end: Vec3(-0.26, -0.56, 0.03),
      shaftRadius: 0.075,
      side: 'left',
      kind: AnatomyBoneKind.pelvisWing,
    ),
    const AnatomyBone3d(
      name: 'Greater trochanter (R)',
      start: Vec3(0.24, -0.56, 0.01),
      end: Vec3(0.26, -0.66, 0.0),
      shaftRadius: 0.034,
      side: 'right',
    ),
    const AnatomyBone3d(
      name: 'Greater trochanter (L)',
      start: Vec3(-0.24, -0.56, 0.01),
      end: Vec3(-0.26, -0.66, 0.0),
      shaftRadius: 0.034,
      side: 'left',
    ),
  ];

  static const List<AnatomyBone3d> _pelvisBones = <AnatomyBone3d>[
    AnatomyBone3d(
      name: 'Sacrum',
      start: Vec3(0, 0.28, -0.08),
      end: Vec3(0, -0.06, -0.06),
      shaftRadius: 0.072,
      proximalRadius: 0.105,
      distalRadius: 0.046,
      kind: AnatomyBoneKind.vertebra,
    ),
    AnatomyBone3d(
      name: 'Iliac wing (R)',
      start: Vec3(0.07, 0.24, -0.04),
      end: Vec3(0.32, -0.06, 0.04),
      shaftRadius: 0.115,
      side: 'right',
      kind: AnatomyBoneKind.pelvisWing,
    ),
    AnatomyBone3d(
      name: 'Iliac wing (L)',
      start: Vec3(-0.07, 0.24, -0.04),
      end: Vec3(-0.32, -0.06, 0.04),
      shaftRadius: 0.115,
      side: 'left',
      kind: AnatomyBoneKind.pelvisWing,
    ),
    AnatomyBone3d(
      name: 'Pubic arch (R)',
      start: Vec3(0.0, -0.18, 0.10),
      end: Vec3(0.22, -0.12, 0.02),
      shaftRadius: 0.028,
      side: 'right',
      curveOffset: Vec3(0.04, -0.06, 0.02),
    ),
    AnatomyBone3d(
      name: 'Pubic arch (L)',
      start: Vec3(0.0, -0.18, 0.10),
      end: Vec3(-0.22, -0.12, 0.02),
      shaftRadius: 0.028,
      side: 'left',
      curveOffset: Vec3(-0.04, -0.06, 0.02),
    ),
    AnatomyBone3d(
      name: 'Proximal femur (R)',
      start: Vec3(0.22, -0.12, 0.02),
      end: Vec3(0.26, -0.68, 0.0),
      shaftRadius: 0.044,
      proximalRadius: 0.070,
      distalRadius: 0.056,
      side: 'right',
      curveOffset: Vec3(0.03, 0, 0.015),
    ),
    AnatomyBone3d(
      name: 'Proximal femur (L)',
      start: Vec3(-0.22, -0.12, 0.02),
      end: Vec3(-0.26, -0.68, 0.0),
      shaftRadius: 0.044,
      proximalRadius: 0.070,
      distalRadius: 0.056,
      side: 'left',
      curveOffset: Vec3(-0.03, 0, 0.015),
    ),
  ];

  static const List<AnatomyBone3d> _paediatricBones = <AnatomyBone3d>[
    AnatomyBone3d(
      name: 'Cranium',
      start: Vec3(0, 0.85, 0),
      end: Vec3(0, 0.60, 0),
      shaftRadius: 0.115,
      kind: AnatomyBoneKind.cranium,
    ),
    AnatomyBone3d(
      name: 'Spine',
      start: Vec3(0, 0.56, -0.02),
      end: Vec3(0, 0.10, -0.02),
      shaftRadius: 0.028,
      kind: AnatomyBoneKind.vertebra,
    ),
    AnatomyBone3d(
      name: 'Pelvis (R)',
      start: Vec3(0.02, 0.12, 0),
      end: Vec3(0.14, 0.04, 0),
      shaftRadius: 0.042,
      side: 'right',
      kind: AnatomyBoneKind.pelvisWing,
    ),
    AnatomyBone3d(
      name: 'Pelvis (L)',
      start: Vec3(-0.02, 0.12, 0),
      end: Vec3(-0.14, 0.04, 0),
      shaftRadius: 0.042,
      side: 'left',
      kind: AnatomyBoneKind.pelvisWing,
    ),
    AnatomyBone3d(
      name: 'Arm bone (R)',
      start: Vec3(0.22, 0.47, 0),
      end: Vec3(0.30, 0.06, 0.04),
      shaftRadius: 0.018,
      proximalRadius: 0.028,
      distalRadius: 0.026,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Arm bone (L)',
      start: Vec3(-0.22, 0.47, 0),
      end: Vec3(-0.30, 0.06, 0.04),
      shaftRadius: 0.018,
      proximalRadius: 0.028,
      distalRadius: 0.026,
      side: 'left',
    ),
    AnatomyBone3d(
      name: 'Femur (R)',
      start: Vec3(0.11, 0.06, 0),
      end: Vec3(0.115, -0.32, 0),
      shaftRadius: 0.022,
      proximalRadius: 0.036,
      distalRadius: 0.036,
      side: 'right',
      bilobedDistal: true,
    ),
    AnatomyBone3d(
      name: 'Tibia (R)',
      start: Vec3(0.115, -0.34, 0),
      end: Vec3(0.12, -0.71, 0),
      shaftRadius: 0.018,
      proximalRadius: 0.032,
      distalRadius: 0.024,
      side: 'right',
    ),
    AnatomyBone3d(
      name: 'Femur (L)',
      start: Vec3(-0.11, 0.06, 0),
      end: Vec3(-0.115, -0.32, 0),
      shaftRadius: 0.022,
      proximalRadius: 0.036,
      distalRadius: 0.036,
      side: 'left',
      bilobedDistal: true,
    ),
    AnatomyBone3d(
      name: 'Tibia (L)',
      start: Vec3(-0.115, -0.34, 0),
      end: Vec3(-0.12, -0.71, 0),
      shaftRadius: 0.018,
      proximalRadius: 0.032,
      distalRadius: 0.024,
      side: 'left',
    ),
  ];
}

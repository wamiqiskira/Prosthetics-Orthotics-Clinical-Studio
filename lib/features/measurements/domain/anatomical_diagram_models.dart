import 'dart:convert';

import '../../../core/constants/clinical_constants.dart';
import '../../anatomy/domain/anatomy_models.dart';

/// Logical clinical grouping for all 31 supported P&O measurement models.
enum DiagramGroup {
  lowerLimbProsthetic('Lower limb prosthetics'),
  upperLimbProsthetic('Upper limb prosthetics'),
  lowerLimbOrthotic('Lower limb orthotics'),
  upperLimbOrthotic('Upper limb orthotics'),
  spinalOrthotic('Spinal orthotics');

  const DiagramGroup(this.label);
  final String label;
}

/// Complete catalog of 31 clinically accurate P&O anatomical measurement models
/// covering all 5 clinical reference sheets:
/// - Lower Limb Prosthetics (6): HD, AK, KD, BK, Syme's, Partial Foot
/// - Upper Limb Prosthetics (7): SD, AE, ED, BE, WD, Partial Hand, Finger/Thumb
/// - Lower Limb Orthotics (8): HKAFO, KAFO, Caliper, KO, AFO, SMO, FO Insoles, CTEV Boots & Bar
/// - Upper Limb Orthotics (5): SO/SEWHO, Humeral (HO/Sarmiento), EO/EWHO, WHO/WO, Hand/Finger/Thumb Spica
/// - Spinal Orthotics (5): CO, CTO, TLSO/Scoliosis, LSO/SIO, Halo-Vest
enum DiagramFamily {
  // ---- Lower Limb Prosthetics (6) ----
  hipDisarticulationProsthetic(
    'hip_disarticulation',
    'Hip disarticulation (HD)',
    'HD pelvic & limb measurements',
    'Hip disarticulation (HD)',
    'Iliac crest',
    'Sound leg length',
    'Iliac crest height',
    'Prosthetic length',
    'Pelvic height',
    group: DiagramGroup.lowerLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.pelvis,
  ),
  akProsthetic(
    'ak_prosthetic',
    'Above knee (AK)',
    'Above knee circumferential (affected side)',
    'Above knee (AK / Transfemoral)',
    'Ischial level',
    'Sound leg length',
    'Sound knee height',
    'Ischial to distal end',
    'Greater trochanter to distal end',
    group: DiagramGroup.lowerLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.lowerLimb,
  ),
  kdProsthetic(
    'kd_prosthetic',
    'Knee disarticulation (KD)',
    'Knee disarticulation circumferential',
    'Knee disarticulation (KD)',
    'Ischial level',
    'Sound leg length',
    'Sound knee height',
    'Ischial to distal end',
    'Trochanter to condyles',
    group: DiagramGroup.lowerLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.lowerLimb,
  ),
  bkProsthetic(
    'bk_prosthetic',
    'Below knee (BK)',
    'Below knee circumferential (affected side)',
    'Below knee (BK / Transtibial)',
    'MPT',
    'Sound leg length',
    'MPT height (sound)',
    'MPT to distal end',
    'Fibular head height',
    group: DiagramGroup.lowerLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.lowerLimb,
  ),
  symesProsthetic(
    'symes_prosthetic',
    "Syme's (Ankle disart.)",
    "Syme's circumferential (affected side)",
    "Syme's (Ankle disarticulation)",
    'MPT',
    'Sound leg length',
    'Sound ankle height',
    'MPT to distal end',
    'Tibial plateau to distal end',
    group: DiagramGroup.lowerLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.lowerLimb,
  ),
  partialFootProsthetic(
    'partial_foot_prosthetic',
    'Partial foot',
    'Partial foot circumference & width',
    'Partial foot prosthesis',
    'Heel',
    'Total foot length (sound)',
    'Heel to 1st MTP (sound)',
    'Stump length',
    'Heel to distal end',
    group: DiagramGroup.lowerLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.foot,
  ),

  // ---- Upper Limb Prosthetics (7) ----
  shoulderDisarticulationProsthetic(
    'shoulder_disarticulation',
    'Shoulder disarticulation (SD)',
    'SD trunk & sound arm measurements',
    'Shoulder disarticulation (SD)',
    'Acromion',
    'Sound arm length',
    'Acromion to elbow (sound)',
    'Axilla to waist',
    'Shoulder width',
    group: DiagramGroup.upperLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.upperLimb,
  ),
  aeProsthetic(
    'ae_prosthetic',
    'Above elbow (AE)',
    'Above elbow circumferential (humerus only)',
    'Above elbow (AE / Transhumeral)',
    'Axilla',
    'Sound arm length',
    'Sound acromion to elbow',
    'Axilla to distal end',
    'Acromion to distal end',
    group: DiagramGroup.upperLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.upperLimb,
  ),
  edProsthetic(
    'ed_prosthetic',
    'Elbow disarticulation (ED)',
    'Elbow disarticulation circumferential (humerus)',
    'Elbow disarticulation (ED)',
    'Axilla / Acromion',
    'Sound arm length',
    'Sound acromion to elbow',
    'Acromion to distal end',
    'Axilla to epicondyles',
    group: DiagramGroup.upperLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.upperLimb,
  ),
  beProsthetic(
    'be_prosthetic',
    'Below elbow (BE)',
    'Below elbow circumferential (forearm stump)',
    'Below elbow (BE / Transradial)',
    'Epicondyle',
    'Sound forearm length',
    'Sound arm length',
    'Epicondyle to distal end',
    'Olecranon to distal end',
    group: DiagramGroup.upperLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.upperLimb,
  ),
  wdProsthetic(
    'wd_prosthetic',
    'Wrist disarticulation (WD)',
    'Wrist disarticulation circumferential',
    'Wrist disarticulation (WD)',
    'Epicondyle',
    'Sound hand length',
    'Sound forearm length',
    'Epicondyle to distal end',
    'Olecranon to styloids',
    group: DiagramGroup.upperLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.upperLimb,
  ),
  partialHandProsthetic(
    'partial_hand_prosthetic',
    'Partial hand',
    'Partial hand circumference & width',
    'Partial hand prosthesis',
    'Wrist crease',
    'Sound hand length',
    'Sound palm length',
    'Stump length',
    'Wrist to distal end',
    group: DiagramGroup.upperLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.hand,
  ),
  fingerThumbProsthetic(
    'finger_thumb_prosthetic',
    'Finger / Thumb',
    'Finger / thumb digit measurements',
    'Finger / Thumb amputation',
    'PIP / MCP base',
    'Sound digit length',
    'Sound DIP to tip',
    'Stump length',
    'Residual base to tip',
    group: DiagramGroup.upperLimbProsthetic,
    isOrthotic: false,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.hand,
  ),

  // ---- Lower Limb Orthotics (8) ----
  hkafoOrthotic(
    'hkafo_orthotic',
    'HKAFO / Hip',
    'HKAFO circumferential levels (waist to foot)',
    'HKAFO (Hip-Knee-Ankle-Foot)',
    'Waist / Iliac crest',
    'Trochanter height',
    'Trochanter to knee',
    'Knee center to floor',
    'Waist to floor',
    group: DiagramGroup.lowerLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.pelvis,
  ),
  kafoOrthotic(
    'kafo_orthotic',
    'KAFO',
    'KAFO circumferential levels (ischium to foot)',
    'KAFO (Knee-Ankle-Foot)',
    'Ischial / Prox thigh',
    'Proximal thigh height',
    'Knee joint height',
    'Ischial to knee',
    'Foot length',
    group: DiagramGroup.lowerLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.lowerLimb,
  ),
  caliperOrthotic(
    'caliper_orthotic',
    'Caliper',
    'Caliper circumferential levels (ischium to shoe)',
    'Caliper (Ischial-bearing)',
    'Ischial level',
    'Ischial height',
    'Knee center height',
    'Ankle joint height',
    'Heel height',
    group: DiagramGroup.lowerLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.lowerLimb,
  ),
  koOrthotic(
    'ko_orthotic',
    'KO (Knee)',
    'KO circumferential levels (around knee)',
    'KO (Knee orthosis)',
    'Knee / Patella',
    'Thigh trimline to knee',
    'Knee to calf trimline',
    'Trochanter to knee',
    'Knee to floor',
    group: DiagramGroup.lowerLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.lowerLimb,
  ),
  afoOrthotic(
    'afo_orthotic',
    'AFO',
    'AFO circumferential levels (intact foot)',
    'AFO (Ankle-Foot orthosis)',
    '2 cm < Fib head',
    'Fibular head height',
    'Malleolus height',
    'Heel-instep circ.',
    'Foot length',
    group: DiagramGroup.lowerLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.lowerLimb,
  ),
  smoOrthotic(
    'smo_orthotic',
    'SMO',
    'SMO ankle & midfoot measurements',
    'SMO (Supramalleolar orthosis)',
    'Supramalleolar',
    'Foot length',
    'Malleolus height',
    'Arch height',
    'Forefoot length',
    group: DiagramGroup.lowerLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.foot,
  ),
  foInsoleOrthotic(
    'fo_insole_orthotic',
    'Foot insoles (FO / UCBL)',
    'Plantar foot & arch measurements',
    'Foot insoles (FO / UCBL)',
    'Heel',
    'Total foot length',
    'Heel to 1st MTP',
    'Heel to 5th MTP',
    'Arch length',
    group: DiagramGroup.lowerLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.foot,
  ),
  ctevBootsBarOrthotic(
    'ctev_boots_bar',
    'CTEV Boots & Bar',
    'Bilateral clubfoot boots & bar',
    'CTEV Boots & Bar (Denis Browne)',
    'Heel',
    'Foot length (R)',
    'Foot length (L)',
    'Shoulder width (bar)',
    'Heel-to-ankle height',
    group: DiagramGroup.lowerLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.foot,
  ),

  // ---- Upper Limb Orthotics (5) ----
  soSewhoOrthotic(
    'so_sewho_orthotic',
    'SO / SEWHO (Shoulder)',
    'Shoulder & total arm measurements',
    'SO / SEWHO (Shoulder orthosis)',
    'Acromion',
    'Total arm length',
    'Acromion to elbow',
    'Elbow to wrist',
    'Axilla to waist',
    group: DiagramGroup.upperLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.upperLimb,
  ),
  humeralOrthotic(
    'humeral_orthotic',
    'Humeral (HO / Sarmiento)',
    'Humeral cuff levels (humerus only)',
    'Humeral orthosis (HO / Sarmiento)',
    'Axilla',
    'Acromion to elbow',
    'Axilla to epicondyle',
    'Deltoid to epicondyle',
    'Mid-humeral offset',
    group: DiagramGroup.upperLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.upperLimb,
  ),
  eoEwhoOrthotic(
    'eo_ewho_orthotic',
    'EO / EWHO (Elbow)',
    'Elbow & forearm orthotic levels',
    'EO / EWHO (Elbow orthosis)',
    'Proximal arm',
    'Axilla to elbow',
    'Elbow to wrist',
    'Elbow to hand length',
    'Proximal cuff length',
    group: DiagramGroup.upperLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.upperLimb,
  ),
  whoWoOrthotic(
    'who_wo_orthotic',
    'WHO / WO (Wrist-Hand)',
    'Forearm, wrist & palm levels (intact hand)',
    'WHO / WO (Wrist-Hand orthosis)',
    'Proximal forearm',
    'Forearm length',
    'Hand length',
    'Elbow to wrist',
    'Wrist to palmar crease',
    group: DiagramGroup.upperLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: true,
    preferred3dModel: AnatomyModelId.hand,
  ),
  handFingerOrthotic(
    'hand_finger_orthotic',
    'Hand / Finger / Thumb Spica',
    'Hand, thumb & finger measurements',
    'HO / FO / Thumb Spica',
    'Wrist crease',
    'Hand length',
    'Finger length',
    'Thumb length',
    'Palm length',
    group: DiagramGroup.upperLimbOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.hand,
  ),

  // ---- Spinal Orthotics (5) ----
  cervicalOrthotic(
    'cervical_orthotic',
    'CO (Cervical collar)',
    'Cervical collar neck & chin measurements',
    'CO (Cervical orthosis)',
    'Base of neck',
    'Chin to sternal notch',
    'Occiput to trapezius',
    'Posterior neck height',
    'Anterior collar height',
    group: DiagramGroup.spinalOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.spine,
  ),
  ctoOrthotic(
    'cto_orthotic',
    'CTO (Cervicothoracic)',
    'CTO neck & upper chest measurements',
    'CTO (Cervicothoracic orthosis)',
    'Sternal notch',
    'Chin to sternal notch',
    'Sternal notch to xiphoid',
    'Occiput to T4 level',
    'Acromion to axilla',
    group: DiagramGroup.spinalOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.spine,
  ),
  spinalOrthotic(
    'spinal_orthotic',
    'TLSO / Scoliosis brace',
    'Trunk transverse plane cross-section',
    'TLSO / Scoliosis brace (Boston)',
    'Iliac crest',
    'Sternal notch to pubis',
    'Xiphoid to pubis',
    'Posterior ht. (C7 to sacrum)',
    'Trochanter to axilla ht.',
    group: DiagramGroup.spinalOrthotic,
    isOrthotic: true,
    isTransverseSpinal: true,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.spine,
  ),
  lsoSioOrthotic(
    'lso_sio_orthotic',
    'LSO / SIO (Lumbar / Pelvis)',
    'Lumbar & pelvic transverse cross-section',
    'LSO / SIO (Lumbosacral / Sacroiliac)',
    'Iliac crest',
    'Xiphoid to pubis',
    'Anterior waist to pubis',
    'Posterior waist to sacrum',
    'Iliac crest to trochanter',
    group: DiagramGroup.spinalOrthotic,
    isOrthotic: true,
    isTransverseSpinal: true,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.pelvis,
  ),
  haloVestOrthotic(
    'halo_vest_orthotic',
    'Halo-Vest orthosis',
    'Cranial halo & thoracic vest measurements',
    'Halo-Vest orthosis',
    'Pin level',
    'Pin to shoulder height',
    'Sternal notch to xiphoid',
    'Upright support height',
    'Anterior vest height',
    group: DiagramGroup.spinalOrthotic,
    isOrthotic: true,
    isTransverseSpinal: false,
    hasHorizontalTube: false,
    preferred3dModel: AnatomyModelId.spine,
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
    required this.group,
    required this.isOrthotic,
    required this.isTransverseSpinal,
    required this.hasHorizontalTube,
    required this.preferred3dModel,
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
  final DiagramGroup group;
  final bool isOrthotic;
  final bool isTransverseSpinal;

  /// True when the device uses a horizontal cylindrical limb circumference sheet.
  final bool hasHorizontalTube;

  /// Closest 3D Anatomy Studio model for this device level.
  final AnatomyModelId preferred3dModel;

  /// Whether this family represents a single-bone upper-arm shaft (humerus only).
  bool get isHumeralOnly =>
      this == DiagramFamily.aeProsthetic ||
      this == DiagramFamily.edProsthetic ||
      this == DiagramFamily.humeralOrthotic;

  /// Level truncation filter applied in the 3D Anatomy Studio so absent distal
  /// bones/segments (e.g. radius/ulna in AE, tibia/fibula in AK) are hidden.
  AnatomyLevelFilter get anatomyLevelFilter => switch (this) {
    DiagramFamily.aeProsthetic ||
    DiagramFamily.humeralOrthotic => AnatomyLevelFilter.aboveElbow,
    DiagramFamily.edProsthetic => AnatomyLevelFilter.elbowDisart,
    DiagramFamily.beProsthetic => AnatomyLevelFilter.belowElbow,
    DiagramFamily.wdProsthetic => AnatomyLevelFilter.wristDisart,
    DiagramFamily.akProsthetic => AnatomyLevelFilter.aboveKnee,
    DiagramFamily.kdProsthetic => AnatomyLevelFilter.kneeDisart,
    DiagramFamily.bkProsthetic => AnatomyLevelFilter.belowKnee,
    DiagramFamily.symesProsthetic => AnatomyLevelFilter.symes,
    _ => AnatomyLevelFilter.full,
  };

  /// Restores a persisted [DiagramFamily] value (including legacy aliases).
  static DiagramFamily? fromValue(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final String key = raw.trim().toLowerCase();
    if (key == 'upper_limb_prosthetic') return DiagramFamily.beProsthetic;
    if (key == 'upper_limb_orthotic') return DiagramFamily.whoWoOrthotic;
    for (final DiagramFamily f in DiagramFamily.values) {
      if (f.value == key) return f;
    }
    return null;
  }

  /// Automatically resolves the clinically accurate model from case metadata.
  /// If [diagramOverride] is supplied (e.g., from a custom brace), it takes priority.
  static DiagramFamily fromCase({
    required String domain,
    required String anatomicalRegion,
    String? deviceName,
    String? diagramOverride,
  }) {
    final DiagramFamily? override = fromValue(diagramOverride);
    if (override != null) return override;

    final String dev = (deviceName ?? '').toLowerCase().trim();
    final String dom = domain.toLowerCase().trim();
    final String reg = anatomicalRegion.toLowerCase().trim();
    final bool isOrtho = dom == 'orthotics';

    // ---- 1. Spinal Orthotics (always checked early) ----
    if (reg == 'spine_trunk' ||
        dev.contains('halo') ||
        dev.contains('cervical') ||
        dev.contains('philadelphia') ||
        dev.contains('somi') ||
        dev.contains('minerva') ||
        dev.contains('cto') ||
        dev.contains('tlso') ||
        dev.contains('lso') ||
        dev.contains('sio') ||
        dev.contains('sacroiliac') ||
        dev.contains('scoliosis') ||
        dev.contains('boston') ||
        dev.contains('milwaukee') ||
        dev.contains('jewett') ||
        dev.contains('cash') ||
        dev.contains('spinal')) {
      if (dev.contains('halo')) return DiagramFamily.haloVestOrthotic;
      if (dev.contains('cto') ||
          dev.contains('somi') ||
          dev.contains('minerva') ||
          dev.contains('cervicothoracic')) {
        return DiagramFamily.ctoOrthotic;
      }
      if (dev.contains('cervical') ||
          dev.contains('philadelphia') ||
          RegExp(r'\bco\b').hasMatch(dev)) {
        return DiagramFamily.cervicalOrthotic;
      }
      if (dev.contains('sio') ||
          dev.contains('sacroiliac') ||
          RegExp(r'\blso\b').hasMatch(dev) ||
          dev.contains('lumbosacral')) {
        return DiagramFamily.lsoSioOrthotic;
      }
      return DiagramFamily.spinalOrthotic;
    }

    // ---- 2. Upper Limb ----
    if (reg == 'upper_limb' ||
        dev.contains('finger') ||
        dev.contains('thumb') ||
        dev.contains('hand') ||
        dev.contains('wrist') ||
        dev.contains('transradial') ||
        dev.contains('below elbow') ||
        dev.contains('elbow') ||
        dev.contains('transhumeral') ||
        dev.contains('above elbow') ||
        dev.contains('humeral') ||
        dev.contains('sarmiento') ||
        dev.contains('shoulder') ||
        dev.contains('forequarter') ||
        dev.contains('sewho') ||
        dev.contains('ewho') ||
        dev.contains('who') ||
        dev.contains('sling') ||
        dev.contains('clavicle') ||
        dev.contains('opponens') ||
        dev.contains('mallet') ||
        dev.contains('trigger') ||
        dev.contains('gutter')) {
      if (isOrtho) {
        if (dev.contains('sarmiento') || dev.contains('humeral')) {
          return DiagramFamily.humeralOrthotic;
        }
        if (dev.contains('sewho') ||
            dev.contains('shoulder') ||
            dev.contains('sling') ||
            dev.contains('clavicle') ||
            dev.contains('abduction')) {
          return DiagramFamily.soSewhoOrthotic;
        }
        if (dev.contains('ewho') || dev.contains('elbow')) {
          return DiagramFamily.eoEwhoOrthotic;
        }
        if (dev.contains('thumb') ||
            dev.contains('opponens') ||
            dev.contains('mallet') ||
            dev.contains('trigger') ||
            dev.contains('finger') ||
            dev.contains('resting hand') ||
            dev.contains('functional hand') ||
            dev.contains('gutter')) {
          return DiagramFamily.handFingerOrthotic;
        }
        return DiagramFamily.whoWoOrthotic;
      }

      // Upper-limb prosthetics (strict level order!)
      if (dev.contains('shoulder') || dev.contains('forequarter')) {
        return DiagramFamily.shoulderDisarticulationProsthetic;
      }
      if (dev.contains('elbow disartic')) {
        return DiagramFamily.edProsthetic;
      }
      if (dev.contains('above elbow') ||
          dev.contains('transhumeral') ||
          RegExp(r'\bae\b').hasMatch(dev)) {
        return DiagramFamily.aeProsthetic;
      }
      if (dev.contains('wrist disartic')) {
        return DiagramFamily.wdProsthetic;
      }
      if (dev.contains('partial hand')) {
        return DiagramFamily.partialHandProsthetic;
      }
      if (dev.contains('finger') || dev.contains('thumb')) {
        return DiagramFamily.fingerThumbProsthetic;
      }
      return DiagramFamily.beProsthetic;
    }

    // ---- 3. Lower Limb Orthotics ----
    if (isOrtho) {
      if (dev.contains('ctev') ||
          dev.contains('denis browne') ||
          dev.contains('clubfoot')) {
        return DiagramFamily.ctevBootsBarOrthotic;
      }
      if (dev.contains('caliper')) {
        return DiagramFamily.caliperOrthotic;
      }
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
      if (dev.contains('smo')) {
        return DiagramFamily.smoOrthotic;
      }
      if (dev.contains('ucbl') ||
          dev.contains('insole') ||
          dev.contains('functional fo') ||
          dev.contains('accommodative fo') ||
          RegExp(r'\bfo\b').hasMatch(dev)) {
        return DiagramFamily.foInsoleOrthotic;
      }
      return DiagramFamily.afoOrthotic;
    }

    // ---- 4. Lower Limb Prosthetics ----
    if (dev.contains('hip disartic') || dev.contains('hemipelvectomy')) {
      return DiagramFamily.hipDisarticulationProsthetic;
    }
    if (dev.contains('knee disartic')) {
      return DiagramFamily.kdProsthetic;
    }
    if (dev.contains('transfemoral') ||
        dev.contains('above knee') ||
        RegExp(r'\bak\b').hasMatch(dev)) {
      return DiagramFamily.akProsthetic;
    }
    if (dev.contains('syme') || dev.contains('ankle disartic')) {
      return DiagramFamily.symesProsthetic;
    }
    if (dev.contains('partial foot')) {
      return DiagramFamily.partialFootProsthetic;
    }
    return DiagramFamily.bkProsthetic;
  }

  /// Named clinical landmark labels for tape circumference stations.
  List<String> get defaultStationLabels => switch (this) {
    DiagramFamily.hipDisarticulationProsthetic => const <String>[
      'Waist circ.',
      'Pelvic circ.',
      'Iliac crest circ.',
      'Trochanter circ.',
    ],
    DiagramFamily.partialFootProsthetic => const <String>[
      'Ankle circ.',
      'Instep circ.',
      'Midfoot circ.',
      'Distal stump circ.',
    ],
    DiagramFamily.shoulderDisarticulationProsthetic => const <String>[
      'Chest circ.',
      'Axilla circ.',
      'Shoulder-chest wrap',
      'Waist circ.',
    ],
    DiagramFamily.partialHandProsthetic => const <String>[
      'Wrist circ.',
      'Palm circ.',
      'Proximal stump circ.',
      'Distal stump circ.',
    ],
    DiagramFamily.fingerThumbProsthetic => const <String>[
      'Prox. digit circ.',
      'Distal digit circ.',
      'Sound digit circ.',
      'MCP base circ.',
    ],
    DiagramFamily.afoOrthotic => const <String>[
      '2cm < Fib head',
      'Max calf',
      'Mid calf',
      'Supramalleolar',
      'Across malleoli',
      'Heel-instep',
      'Forefoot (MTH)',
    ],
    DiagramFamily.smoOrthotic => const <String>[
      'Supramalleolar circ.',
      'Midfoot circ.',
      'Instep circ.',
      'Forefoot circ.',
    ],
    DiagramFamily.foInsoleOrthotic => const <String>[
      'Heel circ.',
      'Midfoot circ.',
      'Ball / MTH circ.',
      'Arch girth',
    ],
    DiagramFamily.ctevBootsBarOrthotic => const <String>[
      'Ankle circ. (R)',
      'Ankle circ. (L)',
      'Instep circ. (R)',
      'Instep circ. (L)',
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
    DiagramFamily.caliperOrthotic => const <String>[
      'Ischial / Prox thigh',
      'Mid thigh',
      'Knee joint',
      'Max calf',
      'Ankle joint',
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
    DiagramFamily.soSewhoOrthotic => const <String>[
      'Chest circ.',
      'Bicep circ.',
      'Elbow circ.',
      'Wrist circ.',
    ],
    DiagramFamily.humeralOrthotic => const <String>[
      'Axilla / Prox arm',
      'Mid-humeral',
      'Distal arm',
      'Epicondylar level',
    ],
    DiagramFamily.eoEwhoOrthotic => const <String>[
      'Proximal arm',
      'Elbow joint',
      'Proximal forearm',
      'Mid forearm',
      'Wrist',
    ],
    DiagramFamily.whoWoOrthotic => const <String>[
      'Prox. forearm',
      'Mid-forearm',
      'Dist. forearm',
      'Wrist',
      'Palm / MCP',
    ],
    DiagramFamily.handFingerOrthotic => const <String>[
      'Palm circ.',
      'Thumb circ.',
      'Wrist circ.',
      'Digit circ.',
    ],
    DiagramFamily.cervicalOrthotic => const <String>[
      'Neck circ.',
      'Base of neck circ.',
      'Submandibular wrap',
      'Trapezius base',
    ],
    DiagramFamily.ctoOrthotic => const <String>[
      'Neck circ.',
      'Base of neck',
      'Chest circ. (axilla)',
      'Sternal level',
    ],
    DiagramFamily.haloVestOrthotic => const <String>[
      'Cranial circ. (pin level)',
      'Neck circ.',
      'Chest circ. (axilla)',
      'Waist circ.',
    ],
    DiagramFamily.lsoSioOrthotic => const <String>[
      'Lower rib circ.',
      'Waist circ.',
      'Iliac crest / ASIS circ.',
      'Trochanter / Hip circ.',
    ],
    _ => const <String>[],
  };

  /// AP / ML calliper width, angle, and reference-sheet metrics.
  List<DiagramDiameterSpec> get diameterSpecs => switch (this) {
    DiagramFamily.hipDisarticulationProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'hd_ml_pelvis',
        label: 'Pelvic M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.anthropometer,
      ),
      DiagramDiameterSpec(
        code: 'hd_ap_pelvis',
        label: 'Pelvic A-P depth',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.anthropometer,
      ),
      DiagramDiameterSpec(
        code: 'hd_ml_waist',
        label: 'Waist M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.anthropometer,
      ),
    ],
    DiagramFamily.akProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ak_ml_prox',
        label: 'Stump M-L width',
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
        label: 'Distal M-L',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.kdProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'kd_ml_condyle',
        label: 'Condylar M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'kd_ap_condyle',
        label: 'Condylar A-P depth',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'kd_ml_prox',
        label: 'Proximal thigh M-L',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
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
        label: 'Distal M-L',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.symesProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'sym_ml_mall',
        label: 'Malleolar M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'sym_ap_bulb',
        label: 'Bulbous distal A-P',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'sym_ml_calf',
        label: 'Distal calf M-L',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.partialFootProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'pf_ml_fore',
        label: 'Forefoot M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'pf_heel_w',
        label: 'Heel width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.shoulderDisarticulationProsthetic =>
      const <DiagramDiameterSpec>[
        DiagramDiameterSpec(
          code: 'sd_shoulder_w',
          label: 'Shoulder width',
          type: MeasurementType.width,
          method: MeasurementMethod.anthropometer,
        ),
        DiagramDiameterSpec(
          code: 'sd_ap_chest',
          label: 'Chest A-P depth',
          type: MeasurementType.apDiameter,
          method: MeasurementMethod.anthropometer,
        ),
      ],
    DiagramFamily.aeProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ae_ml_prox',
        label: 'Proximal humeral M-L',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ae_ap_prox',
        label: 'Proximal humeral A-P',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ae_ml_dist',
        label: 'Distal stump M-L',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.edProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ed_ml_epic',
        label: 'Epicondylar M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ed_ap_epic',
        label: 'Epicondylar A-P depth',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
    ],
    DiagramFamily.beProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'be_ml_epic',
        label: 'Epicondylar M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'be_ap_elbow',
        label: 'Proximal forearm A-P',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
    ],
    DiagramFamily.wdProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'wd_ml_styloid',
        label: 'Styloid M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'wd_ap_styloid',
        label: 'Styloid A-P depth',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
    ],
    DiagramFamily.partialHandProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ph_mcp_w',
        label: 'MCP width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ph_palm_ap',
        label: 'Palm A-P depth',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
    ],
    DiagramFamily.fingerThumbProsthetic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ft_digit_w',
        label: 'Digit width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ft_digit_ap',
        label: 'Digit A-P thickness',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
    ],
    DiagramFamily.hkafoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'hkafo_ml_asis',
        label: 'Pelvic / ASIS M-L',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.anthropometer,
      ),
      DiagramDiameterSpec(
        code: 'hkafo_ml_knee',
        label: 'Knee M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'hkafo_ml_ankle',
        label: 'Ankle M-L width',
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
    DiagramFamily.kafoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'kafo_ml_isch',
        label: 'Across ischial tuberosity ML',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'kafo_ml_knee',
        label: 'Knee M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'kafo_ml_ankle',
        label: 'Ankle M-L width',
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
    DiagramFamily.caliperOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'cal_ml_knee',
        label: 'Knee M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'cal_ml_ankle',
        label: 'Ankle M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'cal_foot_len',
        label: 'Foot length',
        type: MeasurementType.linearLength,
        method: MeasurementMethod.measuringTape,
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
        label: 'Knee A-P',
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
    DiagramFamily.afoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'afo_ml_ankle',
        label: 'Malleolus M-L width',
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
    DiagramFamily.smoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'smo_ml_mall',
        label: 'Malleolar M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'smo_fore_w',
        label: 'Forefoot width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.foInsoleOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'fo_fore_w',
        label: 'Forefoot width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'fo_heel_w',
        label: 'Heel width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.ctevBootsBarOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ctev_fore_w',
        label: 'Forefoot width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ctev_heel_w',
        label: 'Heel width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ctev_abd_deg',
        label: 'Abduction angle (°)',
        type: MeasurementType.angle,
        method: MeasurementMethod.goniometer,
        unitOverride: 'deg',
      ),
    ],
    DiagramFamily.soSewhoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'so_shoulder_w',
        label: 'Shoulder width',
        type: MeasurementType.width,
        method: MeasurementMethod.anthropometer,
      ),
    ],
    DiagramFamily.humeralOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'ho_ml_hum',
        label: 'Humeral M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'ho_ap_hum',
        label: 'Humeral A-P depth',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
    ],
    DiagramFamily.eoEwhoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'eo_ml_elbow',
        label: 'Elbow M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'eo_mcp_w',
        label: 'MCP width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.whoWoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'who_ml_wrist',
        label: 'Wrist M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'who_mcp_w',
        label: 'MCP (Palmar) width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'who_dist_palm',
        label: 'Distal palm width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.handFingerOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'hfo_mcp_w',
        label: 'MCP joint width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'hfo_web_w',
        label: 'Web space width',
        type: MeasurementType.width,
        method: MeasurementMethod.slidingCalliper,
      ),
    ],
    DiagramFamily.cervicalOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'co_jaw_w',
        label: 'Mandible / Jaw width',
        type: MeasurementType.width,
        method: MeasurementMethod.spreadingCalliper,
      ),
    ],
    DiagramFamily.ctoOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'cto_jaw_w',
        label: 'Mandible / Jaw width',
        type: MeasurementType.width,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'cto_chest_ap',
        label: 'Chest A-P depth',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.anthropometer,
      ),
    ],
    DiagramFamily.spinalOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'sp_ml_axilla',
        label: 'Axilla M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.anthropometer,
      ),
      DiagramDiameterSpec(
        code: 'sp_ap_chest',
        label: 'Chest A-P depth',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.anthropometer,
      ),
      DiagramDiameterSpec(
        code: 'sp_ml_pelvis',
        label: 'Pelvic / Trochanter M-L',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.anthropometer,
      ),
    ],
    DiagramFamily.lsoSioOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'lso_ml_pelvis',
        label: 'Pelvic M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.anthropometer,
      ),
      DiagramDiameterSpec(
        code: 'lso_ap_pelvis',
        label: 'Pelvic A-P depth',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.anthropometer,
      ),
    ],
    DiagramFamily.haloVestOrthotic => const <DiagramDiameterSpec>[
      DiagramDiameterSpec(
        code: 'halo_ap_cran',
        label: 'Cranial A-P length',
        type: MeasurementType.apDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'halo_ml_cran',
        label: 'Cranial M-L width',
        type: MeasurementType.mlDiameter,
        method: MeasurementMethod.spreadingCalliper,
      ),
      DiagramDiameterSpec(
        code: 'halo_chest_ap',
        label: 'Chest A-P depth',
        type: MeasurementType.apDiameter,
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
/// - **Prosthetic tube families** (BK/AK/KD/Syme's/AE/ED/BE/WD): exact 1"/2cm/2.5cm offsets
/// - **Orthotic & non-tube families**: named clinical anatomical landmarks
List<CircumferenceStationSpec> buildCircumferenceStations({
  required DiagramFamily family,
  required StationStepPreset step,
  int count = 7,
}) {
  final int safeCount = count.clamp(4, 12);
  final List<String> namedLandmarks = family.defaultStationLabels;
  final bool useNamed = namedLandmarks.isNotEmpty;

  return List<CircumferenceStationSpec>.generate(safeCount, (int i) {
    final double dist = i * step.stepValue;
    final String formatted =
        dist == dist.roundToDouble()
            ? dist.toInt().toString()
            : dist.toStringAsFixed(1);
    final String shortTag;
    final String measurementName;
    if (useNamed && i < namedLandmarks.length) {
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
  final List<List<double>> points;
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

/// Separate clinic paper diagram pages matching real clinical paper sketching.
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

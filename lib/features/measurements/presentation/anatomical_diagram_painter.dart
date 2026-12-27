import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../shared/themes/app_colors.dart';
import '../../../shared/widgets/anatomical_bone_renderer.dart';
import '../domain/anatomical_diagram_models.dart';

/// Shared vendor-neutral clinical illustration palette.
class _DiagramPalette {
  static const Color meshLine = Color(0xFF64748B);
  static const Color activeForest = AppColors.primaryLight;
  static const Color activeMintDark = AppColors.primaryDark;
  static const Color landmarkDot = AppColors.lightTextPrimary;
  static const Color bracketLine = Color(0xFF334155);
}

/// High-detail anatomical horizontal wireframe + sculpted osteological
/// circumferential measurement diagram across all prosthetic and orthotic
/// device families.
///
/// Crucially renders **intact feet** on lower-limb orthoses (AFO, KAFO, HKAFO),
/// **open continuous knee segments** on KO, **intact hands** on upper-limb
/// orthoses, and true residual-limb contours only on prosthetic families.
class AnatomicalCircumferentialPainter extends CustomPainter {
  const AnatomicalCircumferentialPainter({
    required this.family,
    required this.stations,
    required this.activeIndex,
    required this.filledIndices,
    required this.isLeftSide,
    required this.isDark,
  });

  final DiagramFamily family;
  final List<CircumferenceStationSpec> stations;
  final int? activeIndex;
  final Set<int> filledIndices;
  final bool isLeftSide;
  final bool isDark;

  /// Returns the screen X fraction `[0..1]` for [st] honoring left/right mirroring.
  static double screenXFraction(
    CircumferenceStationSpec st, {
    required bool isLeftSide,
  }) => isLeftSide ? (1.0 - st.normalizedX) : st.normalizedX;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double limbTop = h * 0.14;
    final double limbBottom = h * 0.72;
    final double limbMidY = (limbTop + limbBottom) / 2;
    final double maxHalfH = (limbBottom - limbTop) * 0.46;

    // Optional horizontal flip for left/right anatomical parity.
    canvas.save();
    if (isLeftSide) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }

    // 1. Soft sculpted anatomical soft-tissue envelope under the wireframe
    final Path silhouette = _buildSilhouettePath(w, limbMidY, maxHalfH);
    NaturalBoneRenderer.drawSculptedTissue(
      canvas,
      silhouette,
      bounds: silhouette.getBounds(),
      isDark: isDark,
      vertical: false,
    );

    // 2. Sculpted osteological internal bones (and intact feet/hands for orthotics!)
    _paintInternalAnatomy(canvas, w, limbMidY, maxHalfH);

    // 3. Curved translucent circumferential measurement wireframe mesh
    _paintWireframeMesh(canvas, w, limbMidY, maxHalfH, silhouette);

    canvas.restore();

    // 4. Crisp vertical callout stems dropping straight down to pill inputs.
    final Color accentColor =
        isDark ? _DiagramPalette.activeMintDark : _DiagramPalette.activeForest;
    final Color stemBase =
        isDark ? const Color(0xFF94A3B8) : _DiagramPalette.bracketLine;
    final Color idleRing =
        isDark
            ? Colors.white.withValues(alpha: 0.32)
            : _DiagramPalette.meshLine.withValues(alpha: 0.42);
    final Color idleText =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155);

    final Paint ringPaint = Paint()..style = PaintingStyle.stroke;
    final Paint dotPaint = Paint();
    final Paint stemPaint = Paint();

    for (final CircumferenceStationSpec st in stations) {
      final double drawX = screenXFraction(st, isLeftSide: isLeftSide) * w;
      final double profileT = (1.0 - ((st.normalizedX - 0.10) / 0.78)).clamp(
        0.0,
        1.0,
      );
      final double halfH = _contourHalfHeight(profileT, maxHalfH);
      final double bottomEdgeY = limbMidY + halfH;
      final bool isActive = activeIndex == st.index;
      final bool isFilled = filledIndices.contains(st.index);

      final Color lineColor =
          isActive
              ? accentColor
              : isFilled
              ? accentColor.withValues(alpha: 0.78)
              : stemBase;

      ringPaint
        ..color =
            isActive
                ? accentColor
                : isFilled
                ? accentColor.withValues(alpha: 0.55)
                : idleRing
        ..strokeWidth = isActive ? 2.8 : (isFilled ? 1.8 : 1.05);

      final Rect oval = Rect.fromCenter(
        center: Offset(drawX, limbMidY),
        width: math.max(10.0, halfH * 0.24),
        height: halfH * 2,
      );
      canvas.drawArc(oval, -math.pi / 2, math.pi, false, ringPaint);

      dotPaint.color = lineColor;
      canvas.drawCircle(
        Offset(drawX, bottomEdgeY),
        isActive ? 4.2 : 2.9,
        dotPaint,
      );

      stemPaint
        ..color = lineColor
        ..strokeWidth = isActive ? 2.3 : 1.4;
      canvas.drawLine(
        Offset(drawX, bottomEdgeY),
        Offset(drawX, h - 1),
        stemPaint,
      );
      canvas.drawLine(
        Offset(drawX - 4, h - 1),
        Offset(drawX + 4, h - 1),
        stemPaint,
      );

      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: st.offsetLabel,
          style: TextStyle(
            fontSize: 9.0,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
            color: isActive ? accentColor : idleText,
          ),
        ),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 74);
      tp.paint(canvas, Offset(drawX - tp.width / 2, limbMidY - halfH - 16));
    }
  }

  /// Anatomical half-height taper from proximal (0 = right) to distal (1 = left).
  double _contourHalfHeight(double tFromProximal, double maxHalfH) {
    switch (family) {
      case DiagramFamily.bkProsthetic:
        if (tFromProximal > 0.84) {
          final double u = ((tFromProximal - 0.84) / 0.16).clamp(0.0, 1.0);
          return maxHalfH * 0.65 * math.sqrt(math.max(0.06, 1.0 - u * u));
        }
        final double calfBelly =
            0.09 * math.sin(((tFromProximal - 0.18).clamp(0.0, 1.0)) * math.pi);
        return maxHalfH * (0.96 - (0.31 * tFromProximal) + calfBelly);

      case DiagramFamily.akProsthetic:
        if (tFromProximal > 0.86) {
          final double u = ((tFromProximal - 0.86) / 0.14).clamp(0.0, 1.0);
          return maxHalfH * 0.58 * math.sqrt(math.max(0.06, 1.0 - u * u));
        }
        final double quadCurve = 0.06 * math.sin(tFromProximal * math.pi);
        return maxHalfH * (1.03 - (0.46 * tFromProximal) + quadCurve);

      case DiagramFamily.upperLimbProsthetic:
        if (tFromProximal > 0.86) {
          final double u = ((tFromProximal - 0.86) / 0.14).clamp(0.0, 1.0);
          return maxHalfH * 0.54 * math.sqrt(math.max(0.06, 1.0 - u * u));
        }
        return maxHalfH *
            (0.84 -
                (0.26 * tFromProximal) +
                0.08 * math.sin(tFromProximal * math.pi * 1.15));

      case DiagramFamily.upperLimbOrthotic:
        // Continuous arm -> elbow -> forearm -> wrist -> palm flare
        if (tFromProximal > 0.82) {
          final double u = (tFromProximal - 0.82) / 0.18;
          return maxHalfH * (0.46 + 0.14 * math.sin(u * math.pi));
        }
        final double bicep = 0.08 * math.sin(tFromProximal * math.pi * 1.9);
        return maxHalfH * (0.82 - (0.34 * tFromProximal) + bicep);

      case DiagramFamily.afoOrthotic:
        // Below fibular head -> gastrocnemius fullness -> Achilles narrowing -> ankle
        final double calf =
            0.14 * math.sin(((tFromProximal * 1.2).clamp(0.0, 1.0)) * math.pi);
        return maxHalfH * (0.82 - (0.28 * tFromProximal) + calf);

      case DiagramFamily.koOrthotic:
        // Open continuous mid-thigh -> knee joint bulge -> mid-calf
        final double knee =
            0.09 * math.exp(-math.pow((tFromProximal - 0.5) / 0.18, 2));
        return maxHalfH * (0.94 - (0.20 * tFromProximal) + knee);

      case DiagramFamily.kafoOrthotic:
        // Ischial/proximal thigh -> knee -> calf -> ankle
        final double calf =
            0.07 * math.exp(-math.pow((tFromProximal - 0.72) / 0.14, 2));
        return maxHalfH * (0.98 - (0.48 * tFromProximal) + calf);

      case DiagramFamily.hkafoOrthotic:
        // Waist/pelvis flare -> hip/trochanter -> thigh -> knee -> calf -> ankle
        final double pelv =
            0.12 * math.exp(-math.pow((tFromProximal - 0.12) / 0.14, 2));
        return maxHalfH * (0.94 - (0.46 * tFromProximal) + pelv);

      case DiagramFamily.spinalOrthotic:
        return maxHalfH *
            (0.84 + 0.14 * math.cos((tFromProximal - 0.15) * math.pi * 2.1));
    }
  }

  Path _buildSilhouettePath(double w, double midY, double maxHalfH) {
    final Path path = Path();
    const int samples = 44;
    for (int i = 0; i <= samples; i++) {
      final double t = i / samples;
      final double x = w * (0.91 - (t * 0.83));
      final double y = midY - _contourHalfHeight(t, maxHalfH);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    for (int i = samples; i >= 0; i--) {
      final double t = i / samples;
      final double x = w * (0.91 - (t * 0.83));
      final double y = midY + _contourHalfHeight(t, maxHalfH);
      path.lineTo(x, y);
    }
    path.close();
    return path;
  }

  void _paintWireframeMesh(
    Canvas canvas,
    double w,
    double midY,
    double maxHalfH,
    Path silhouette,
  ) {
    final Paint meshPaint =
        Paint()
          ..color = (isDark
                  ? const Color(0xFF94A3B8)
                  : _DiagramPalette.meshLine)
              .withValues(alpha: 0.22)
          ..strokeWidth = 0.8
          ..style = PaintingStyle.stroke;

    const List<double> fracLevels = <double>[-0.82, -0.45, 0.0, 0.45, 0.82];
    for (final double f in fracLevels) {
      final Path rib = Path();
      const int steps = 28;
      for (int i = 0; i <= steps; i++) {
        final double t = i / steps;
        final double x = w * (0.91 - (t * 0.83));
        final double y = midY + (_contourHalfHeight(t, maxHalfH) * f);
        if (i == 0) {
          rib.moveTo(x, y);
        } else {
          rib.lineTo(x, y);
        }
      }
      canvas.drawPath(rib, meshPaint);
    }

    const int ringCount = 14;
    for (int i = 0; i <= ringCount; i++) {
      final double t = i / ringCount;
      final double x = w * (0.91 - (t * 0.83));
      final double hh = _contourHalfHeight(t, maxHalfH);
      final Rect oval = Rect.fromCenter(
        center: Offset(x, midY),
        width: math.max(8.0, hh * 0.22),
        height: hh * 2,
      );
      canvas.drawArc(oval, -math.pi / 2, math.pi, false, meshPaint);
    }

    canvas.drawPath(
      silhouette,
      Paint()
        ..color = (isDark ? const Color(0xFFCBD5E1) : _DiagramPalette.meshLine)
            .withValues(alpha: 0.50)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );
  }

  void _paintInternalAnatomy(
    Canvas canvas,
    double w,
    double midY,
    double maxHalfH,
  ) {
    final Paint dotPaint = Paint()..color = _DiagramPalette.landmarkDot;

    switch (family) {
      case DiagramFamily.bkProsthetic:
        AnatomicalBonePaths.drawHorizontalDistalFemur(
          canvas,
          proximalX: w * 0.90,
          jointX: w * 0.67,
          midY: midY,
          maxHalfH: maxHalfH,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawHorizontalTibia(
          canvas,
          proximalX: w * 0.64,
          distalX: w * 0.16,
          midY: midY,
          maxHalfH: maxHalfH,
          isDark: isDark,
          truncated: true,
        );
        AnatomicalBonePaths.drawHorizontalFibula(
          canvas,
          proximalX: w * 0.58,
          distalX: w * 0.20,
          y: midY - maxHalfH * 0.36,
          maxHalfH: maxHalfH,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawPatella(
          canvas,
          center: Offset(w * 0.66, midY - maxHalfH * 0.44),
          radius: maxHalfH * 0.135,
          isDark: isDark,
        );
        canvas.drawCircle(
          Offset(w * 0.66, midY + maxHalfH * 0.02),
          3.4,
          dotPaint,
        );
        canvas.drawCircle(
          Offset(w * 0.55, midY - maxHalfH * 0.48),
          3.4,
          dotPaint,
        );
        canvas.drawCircle(
          Offset(w * 0.13, midY + maxHalfH * 0.01),
          3.4,
          dotPaint,
        );

      case DiagramFamily.akProsthetic:
        _drawHemipelvisStub(canvas, w, midY, maxHalfH);
        AnatomicalBonePaths.drawHorizontalProximalFemur(
          canvas,
          headX: w * 0.80,
          distalX: w * 0.17,
          midY: midY,
          maxHalfH: maxHalfH,
          isDark: isDark,
        );
        canvas.drawCircle(
          Offset(w * 0.78, midY + maxHalfH * 0.38),
          3.4,
          dotPaint,
        );
        canvas.drawCircle(
          Offset(w * 0.69, midY - maxHalfH * 0.42),
          3.4,
          dotPaint,
        );
        canvas.drawCircle(Offset(w * 0.14, midY), 3.4, dotPaint);

      case DiagramFamily.upperLimbProsthetic:
        AnatomicalBonePaths.drawHorizontalUpperLimb(
          canvas,
          proximalX: w * 0.90,
          elbowX: w * 0.62,
          distalX: w * 0.15,
          midY: midY,
          maxHalfH: maxHalfH,
          isIntactHand: false,
          isDark: isDark,
        );
        canvas.drawCircle(
          Offset(w * 0.62, midY - maxHalfH * 0.30),
          3.2,
          dotPaint,
        );
        canvas.drawCircle(Offset(w * 0.14, midY), 3.2, dotPaint);

      case DiagramFamily.upperLimbOrthotic:
        AnatomicalBonePaths.drawHorizontalUpperLimb(
          canvas,
          proximalX: w * 0.90,
          elbowX: w * 0.64,
          distalX: w * 0.10,
          midY: midY,
          maxHalfH: maxHalfH,
          isIntactHand: true,
          isDark: isDark,
        );
        canvas.drawCircle(
          Offset(w * 0.64, midY - maxHalfH * 0.28),
          3.0,
          dotPaint,
        );
        canvas.drawCircle(Offset(w * 0.28, midY), 3.0, dotPaint); // Wrist

      case DiagramFamily.afoOrthotic:
        AnatomicalBonePaths.drawHorizontalTibia(
          canvas,
          proximalX: w * 0.89,
          distalX: w * 0.23,
          midY: midY + maxHalfH * 0.04,
          maxHalfH: maxHalfH,
          isDark: isDark,
          truncated: false,
        );
        AnatomicalBonePaths.drawHorizontalFibula(
          canvas,
          proximalX: w * 0.82,
          distalX: w * 0.24,
          y: midY - maxHalfH * 0.26,
          maxHalfH: maxHalfH,
          isDark: isDark,
        );
        // Full intact plantigrade foot at 90°!
        AnatomicalBonePaths.drawHorizontalIntactFoot(
          canvas,
          ankleX: w * 0.21,
          ankleY: midY + maxHalfH * 0.02,
          footLength: w * 0.15,
          footHeight: maxHalfH * 0.72,
          isDark: isDark,
        );
        canvas.drawCircle(
          Offset(w * 0.79, midY - maxHalfH * 0.34),
          3.4,
          dotPaint,
        );
        canvas.drawCircle(
          Offset(w * 0.24, midY - maxHalfH * 0.24),
          3.4,
          dotPaint,
        );

      case DiagramFamily.koOrthotic:
        // Open continuous knee segment (femur -> patella -> tibia/fibula)
        AnatomicalBonePaths.drawHorizontalDistalFemur(
          canvas,
          proximalX: w * 0.91,
          jointX: w * 0.51,
          midY: midY,
          maxHalfH: maxHalfH,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawHorizontalTibia(
          canvas,
          proximalX: w * 0.49,
          distalX: w * 0.09,
          midY: midY,
          maxHalfH: maxHalfH,
          isDark: isDark,
          truncated: false,
        );
        AnatomicalBonePaths.drawHorizontalFibula(
          canvas,
          proximalX: w * 0.44,
          distalX: w * 0.10,
          y: midY - maxHalfH * 0.32,
          maxHalfH: maxHalfH,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawPatella(
          canvas,
          center: Offset(w * 0.50, midY - maxHalfH * 0.40),
          radius: maxHalfH * 0.15,
          isDark: isDark,
        );
        canvas.drawCircle(Offset(w * 0.50, midY), 3.4, dotPaint);

      case DiagramFamily.kafoOrthotic:
        // Ischial tuberosity -> full femur -> patella -> tibia/fibula -> intact foot!
        _drawHemipelvisStub(canvas, w, midY, maxHalfH);
        AnatomicalBonePaths.drawHorizontalProximalFemur(
          canvas,
          headX: w * 0.84,
          distalX: w * 0.52,
          midY: midY,
          maxHalfH: maxHalfH * 0.92,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawPatella(
          canvas,
          center: Offset(w * 0.51, midY - maxHalfH * 0.34),
          radius: maxHalfH * 0.12,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawHorizontalTibia(
          canvas,
          proximalX: w * 0.49,
          distalX: w * 0.21,
          midY: midY + maxHalfH * 0.02,
          maxHalfH: maxHalfH * 0.86,
          isDark: isDark,
          truncated: false,
        );
        AnatomicalBonePaths.drawHorizontalFibula(
          canvas,
          proximalX: w * 0.46,
          distalX: w * 0.21,
          y: midY - maxHalfH * 0.22,
          maxHalfH: maxHalfH * 0.82,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawHorizontalIntactFoot(
          canvas,
          ankleX: w * 0.19,
          ankleY: midY + maxHalfH * 0.02,
          footLength: w * 0.13,
          footHeight: maxHalfH * 0.68,
          isDark: isDark,
        );
        canvas.drawCircle(
          Offset(w * 0.80, midY + maxHalfH * 0.34),
          3.2,
          dotPaint,
        );
        canvas.drawCircle(Offset(w * 0.50, midY), 3.2, dotPaint);

      case DiagramFamily.hkafoOrthotic:
        // Pelvic band + hip joint + full leg + intact foot!
        _drawHemipelvisStub(canvas, w, midY, maxHalfH * 1.05);
        AnatomicalBonePaths.drawHorizontalProximalFemur(
          canvas,
          headX: w * 0.78,
          distalX: w * 0.49,
          midY: midY,
          maxHalfH: maxHalfH * 0.88,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawPatella(
          canvas,
          center: Offset(w * 0.48, midY - maxHalfH * 0.32),
          radius: maxHalfH * 0.11,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawHorizontalTibia(
          canvas,
          proximalX: w * 0.46,
          distalX: w * 0.20,
          midY: midY + maxHalfH * 0.02,
          maxHalfH: maxHalfH * 0.82,
          isDark: isDark,
          truncated: false,
        );
        AnatomicalBonePaths.drawHorizontalIntactFoot(
          canvas,
          ankleX: w * 0.18,
          ankleY: midY + maxHalfH * 0.02,
          footLength: w * 0.125,
          footHeight: maxHalfH * 0.66,
          isDark: isDark,
        );
        canvas.drawCircle(
          Offset(w * 0.85, midY - maxHalfH * 0.40),
          3.2,
          dotPaint,
        );
        canvas.drawCircle(
          Offset(w * 0.72, midY - maxHalfH * 0.36),
          3.2,
          dotPaint,
        );
        canvas.drawCircle(Offset(w * 0.48, midY), 3.2, dotPaint);

      case DiagramFamily.spinalOrthotic:
        AnatomicalBonePaths.drawTransverseTrunkSection(
          canvas,
          size: Size(w, maxHalfH * 2.4),
          hasRibs: true,
          isPelvic: false,
          levelLabel: 'Axilla / Chest',
          isDark: isDark,
          activeMetric: null,
        );
    }
  }

  void _drawHemipelvisStub(
    Canvas canvas,
    double w,
    double midY,
    double maxHalfH,
  ) {
    final Path hemipelvis =
        Path()
          ..moveTo(w * 0.90, midY - maxHalfH * 0.62)
          ..cubicTo(
            w * 0.78,
            midY - maxHalfH * 0.58,
            w * 0.75,
            midY - maxHalfH * 0.14,
            w * 0.78,
            midY + maxHalfH * 0.20,
          )
          ..cubicTo(
            w * 0.80,
            midY + maxHalfH * 0.48,
            w * 0.85,
            midY + maxHalfH * 0.56,
            w * 0.90,
            midY + maxHalfH * 0.50,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      hemipelvis,
      bounds: hemipelvis.getBounds(),
      isDark: isDark,
      vertical: false,
    );
    NaturalBoneRenderer.drawArticularCartilage(
      canvas,
      Offset(w * 0.79, midY - maxHalfH * 0.22),
      w * 0.03,
      maxHalfH * 0.20,
      isDark: isDark,
    );
  }

  @override
  bool shouldRepaint(covariant AnatomicalCircumferentialPainter oldDelegate) {
    return oldDelegate.family != family ||
        oldDelegate.stations != stations ||
        oldDelegate.activeIndex != activeIndex ||
        oldDelegate.filledIndices != filledIndices ||
        oldDelegate.isLeftSide != isLeftSide ||
        oldDelegate.isDark != isDark;
  }
}

/// Interactive **Transverse (Axial) Plane** cross-section painter for spinal
/// orthoses (TLSO / LSO / Boston / scoliosis braces).
class TransverseSpinalDiagramPainter extends CustomPainter {
  const TransverseSpinalDiagramPainter({
    required this.level,
    required this.isDark,
    required this.activeMetric,
    this.showScoliosisVectors = true,
  });

  final TransverseSpinalLevel level;
  final bool isDark;
  final int? activeMetric; // 0=Circ, 1=ML, 2=AP
  final bool showScoliosisVectors;

  @override
  void paint(Canvas canvas, Size size) {
    AnatomicalBonePaths.drawTransverseTrunkSection(
      canvas,
      size: size,
      hasRibs: level.hasRibs,
      isPelvic: level.isPelvic,
      levelLabel: level.label,
      isDark: isDark,
      activeMetric: activeMetric,
      showScoliosisVectors: showScoliosisVectors,
    );
  }

  @override
  bool shouldRepaint(covariant TransverseSpinalDiagramPainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.isDark != isDark ||
        oldDelegate.activeMetric != activeMetric ||
        oldDelegate.showScoliosisVectors != showScoliosisVectors;
  }
}

/// Bilateral anterior standing anatomical longitudinal dimension diagram.
///
/// Renders intact feet on ALL sound legs and ALL lower-limb orthoses
/// (AFO, KO, KAFO, HKAFO), device-specific orthosis span highlights,
/// natural upper-limb anatomy with intact hands, and coronal scoliosis spine
/// with dynamic Cobb angle end-vertebra tangent lines.
class AnatomicalLongitudinalPainter extends CustomPainter {
  const AnatomicalLongitudinalPainter({
    required this.family,
    required this.isLeftAffected,
    required this.activeFieldIndex,
    required this.filledIndices,
    required this.isDark,
    this.primaryCobbDeg,
  });

  final DiagramFamily family;
  final bool isLeftAffected;
  final int? activeFieldIndex;
  final Set<int> filledIndices;
  final bool isDark;
  final double? primaryCobbDeg;

  @override
  void paint(Canvas canvas, Size size) {
    switch (family) {
      case DiagramFamily.upperLimbProsthetic:
      case DiagramFamily.upperLimbOrthotic:
        _paintUpperLimb(canvas, size);
      case DiagramFamily.spinalOrthotic:
        _paintSpinal(canvas, size);
      case DiagramFamily.bkProsthetic:
      case DiagramFamily.akProsthetic:
      case DiagramFamily.afoOrthotic:
      case DiagramFamily.koOrthotic:
      case DiagramFamily.kafoOrthotic:
      case DiagramFamily.hkafoOrthotic:
        _paintLowerLimb(canvas, size);
    }
  }

  void _drawBracket(
    Canvas canvas, {
    required int fieldIdx,
    required double x,
    required double y1,
    required double y2,
    required double tickHalf,
  }) {
    final bool active = activeFieldIndex == fieldIdx;
    final bool filled = filledIndices.contains(fieldIdx);
    final Color accentColor =
        isDark ? _DiagramPalette.activeMintDark : _DiagramPalette.activeForest;
    final Color c =
        active
            ? accentColor
            : filled
            ? accentColor.withValues(alpha: 0.85)
            : (isDark ? const Color(0xFFCBD5E1) : _DiagramPalette.bracketLine);
    final Paint bp =
        Paint()
          ..color = c
          ..strokeWidth = active ? 2.6 : 1.7;
    canvas.drawLine(Offset(x, y1), Offset(x, y2), bp);
    canvas.drawLine(Offset(x - tickHalf, y1), Offset(x + tickHalf, y1), bp);
    canvas.drawLine(Offset(x - tickHalf, y2), Offset(x + tickHalf, y2), bp);
  }

  void _drawSideLabel(
    Canvas canvas,
    double x,
    double y,
    String label,
    bool isAffected,
  ) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color:
              isAffected
                  ? (isDark
                      ? _DiagramPalette.activeMintDark
                      : _DiagramPalette.activeForest)
                  : (isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF475569)),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x - tp.width / 2, y));
  }

  void _paintLowerLimb(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double centerX = w / 2;
    final double waistY = h * 0.08;
    final double hipY = h * 0.21;
    final double ischY = h * 0.28;
    final double kneeY = h * 0.52;
    final double floorY = h * 0.89;
    final bool isTruncated = !family.isOrthotic;
    final double distalAffectedY = switch (family) {
      DiagramFamily.akProsthetic => h * 0.42,
      DiagramFamily.bkProsthetic => h * 0.71,
      _ => floorY - 6,
    };

    final double legOffset = math.min(w * 0.095, 38.0);
    final double thighHalfW = math.min(w * 0.068, 25.0);
    final double shaftW = math.min(w * 0.032, 11.5);
    final double footW = math.min(w * 0.078, 30.0);

    final double leftLegX = centerX - legOffset;
    final double rightLegX = centerX + legOffset;
    final double soundX = isLeftAffected ? rightLegX : leftLegX;
    final double affectedX = isLeftAffected ? leftLegX : rightLegX;
    final bool soundIsLateralLeft = !isLeftAffected;
    final bool affectedIsLateralLeft = isLeftAffected;

    // 1. Intact sound leg + intact standing foot!
    final Path soundContour =
        AnatomicalBonePaths.buildNaturalStandingLegContour(
          centerX: soundX,
          hipY: hipY,
          kneeY: kneeY,
          distalY: floorY - 12,
          thighHalfW: thighHalfW,
          isLateralLeft: soundIsLateralLeft,
          truncated: false,
        );
    NaturalBoneRenderer.drawSculptedTissue(
      canvas,
      soundContour,
      bounds: soundContour.getBounds(),
      isDark: isDark,
      vertical: true,
      isGhost: true,
    );
    AnatomicalBonePaths.drawVerticalFemur(
      canvas,
      hipX: soundX + (soundIsLateralLeft ? 5 : -5),
      hipY: hipY,
      kneeX: soundX,
      kneeY: kneeY - 2,
      shaftWidth: shaftW * 0.90,
      isLateralLeft: soundIsLateralLeft,
      isDark: isDark,
      opacity: 0.34,
    );
    AnatomicalBonePaths.drawVerticalTibia(
      canvas,
      kneeX: soundX,
      kneeY: kneeY + 3,
      distalY: floorY - 14,
      shaftWidth: shaftW * 0.88,
      isLateralLeft: soundIsLateralLeft,
      isDark: isDark,
      opacity: 0.32,
    );
    AnatomicalBonePaths.drawNaturalStandingFoot(
      canvas,
      ankleX: soundX,
      floorY: floorY,
      footWidth: footW,
      isLateralLeft: soundIsLateralLeft,
      isDark: isDark,
      opacity: 0.42,
    );

    // 2. Affected leg contour (intact foot on ALL orthotics!)
    final Path affectedContour =
        AnatomicalBonePaths.buildNaturalStandingLegContour(
          centerX: affectedX,
          hipY: hipY,
          kneeY: kneeY,
          distalY: isTruncated ? distalAffectedY : floorY - 12,
          thighHalfW: thighHalfW,
          isLateralLeft: affectedIsLateralLeft,
          truncated: isTruncated,
        );
    NaturalBoneRenderer.drawSculptedTissue(
      canvas,
      affectedContour,
      bounds: affectedContour.getBounds(),
      isDark: isDark,
      vertical: true,
    );

    // Subtle orthosis coverage band highlighting device span on affected limb
    if (family.isOrthotic) {
      final Color bandFill = (isDark
              ? AppColors.primaryDark
              : AppColors.primaryLight)
          .withValues(alpha: 0.14);
      final Color bandStroke = (isDark
              ? AppColors.primaryDark
              : AppColors.primaryLight)
          .withValues(alpha: 0.65);
      final (double bandTop, double bandBot) = switch (family) {
        DiagramFamily.afoOrthotic => (kneeY + 12, floorY + 2),
        DiagramFamily.koOrthotic => (
          hipY + (kneeY - hipY) * 0.48,
          kneeY + (floorY - kneeY) * 0.42,
        ),
        DiagramFamily.kafoOrthotic => (ischY - 4, floorY + 2),
        DiagramFamily.hkafoOrthotic => (waistY + 6, floorY + 2),
        _ => (kneeY, floorY),
      };
      final RRect braceRect = RRect.fromRectAndRadius(
        Rect.fromLTRB(
          affectedX - thighHalfW * 0.92,
          bandTop,
          affectedX + thighHalfW * 0.92,
          bandBot,
        ),
        const Radius.circular(10),
      );
      canvas.drawRRect(braceRect, Paint()..color = bandFill);
      canvas.drawRRect(
        braceRect,
        Paint()
          ..color = bandStroke
          ..strokeWidth = 1.3
          ..style = PaintingStyle.stroke,
      );
      if (family == DiagramFamily.hkafoOrthotic) {
        final RRect pelvicBand = RRect.fromRectAndRadius(
          Rect.fromLTRB(
            centerX - math.min(w * 0.18, 70.0),
            waistY + 6,
            centerX + math.min(w * 0.18, 70.0),
            hipY - 2,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(pelvicBand, Paint()..color = bandFill);
        canvas.drawRRect(
          pelvicBand,
          Paint()
            ..color = bandStroke
            ..strokeWidth = 1.3
            ..style = PaintingStyle.stroke,
        );
      }
    }

    // 3. Natural bilateral pelvis
    AnatomicalBonePaths.drawNaturalPelvis(
      canvas,
      center: Offset(centerX, hipY - h * 0.03),
      width: math.min(w * 0.34, 134.0),
      height: h * 0.16,
      isDark: isDark,
      opacity: 0.94,
    );

    // 4. Osteological bones on affected side
    AnatomicalBonePaths.drawVerticalFemur(
      canvas,
      hipX: affectedX + (affectedIsLateralLeft ? 5 : -5),
      hipY: hipY,
      kneeX: affectedX,
      kneeY:
          family == DiagramFamily.akProsthetic
              ? distalAffectedY - 4
              : kneeY - 2,
      shaftWidth: shaftW,
      isLateralLeft: affectedIsLateralLeft,
      isDark: isDark,
      truncated: family == DiagramFamily.akProsthetic,
    );

    if (family != DiagramFamily.akProsthetic) {
      AnatomicalBonePaths.drawPatella(
        canvas,
        center: Offset(affectedX, kneeY - 3),
        radius: shaftW * 0.68,
        isDark: isDark,
      );
      AnatomicalBonePaths.drawVerticalTibia(
        canvas,
        kneeX: affectedX,
        kneeY: kneeY + 4,
        distalY: isTruncated ? distalAffectedY - 4 : floorY - 14,
        shaftWidth: shaftW,
        isLateralLeft: affectedIsLateralLeft,
        isDark: isDark,
        truncated: family == DiagramFamily.bkProsthetic,
      );
      AnatomicalBonePaths.drawVerticalFibula(
        canvas,
        fibX:
            affectedX +
            (affectedIsLateralLeft ? -shaftW * 0.98 : shaftW * 0.98),
        headY: kneeY + 8,
        distalY: isTruncated ? distalAffectedY - 10 : floorY - 13,
        shaftWidth: shaftW,
        isLateralLeft: affectedIsLateralLeft,
        isDark: isDark,
        truncated: family == DiagramFamily.bkProsthetic,
      );
      if (!isTruncated) {
        AnatomicalBonePaths.drawNaturalStandingFoot(
          canvas,
          ankleX: affectedX,
          floorY: floorY,
          footWidth: footW,
          isLateralLeft: affectedIsLateralLeft,
          isDark: isDark,
          opacity: 0.96,
        );
      }
    }

    // 5. Device-scoped I-beam measurement brackets
    final double soundOuterX = isLeftAffected ? w * 0.88 : w * 0.12;
    final double soundInnerX = isLeftAffected ? w * 0.72 : w * 0.28;
    final double affOuterX = isLeftAffected ? w * 0.12 : w * 0.88;
    final double affInnerX = isLeftAffected ? w * 0.28 : w * 0.72;

    switch (family) {
      case DiagramFamily.afoOrthotic:
        _drawBracket(
          canvas,
          fieldIdx: 0,
          x: affOuterX,
          y1: kneeY + 12,
          y2: floorY,
          tickHalf: 14,
        );
        _drawBracket(
          canvas,
          fieldIdx: 1,
          x: affInnerX,
          y1: floorY - 22,
          y2: floorY,
          tickHalf: 10,
        );
        _drawBracket(
          canvas,
          fieldIdx: 2,
          x: soundInnerX,
          y1: floorY - 26,
          y2: floorY,
          tickHalf: 10,
        );
        _drawBracket(
          canvas,
          fieldIdx: 3,
          x: soundOuterX,
          y1: floorY - 16,
          y2: floorY,
          tickHalf: 13,
        );
      case DiagramFamily.koOrthotic:
        _drawBracket(
          canvas,
          fieldIdx: 0,
          x: affOuterX,
          y1: hipY + (kneeY - hipY) * 0.48,
          y2: kneeY,
          tickHalf: 14,
        );
        _drawBracket(
          canvas,
          fieldIdx: 1,
          x: affInnerX,
          y1: kneeY,
          y2: kneeY + (floorY - kneeY) * 0.42,
          tickHalf: 11,
        );
        _drawBracket(
          canvas,
          fieldIdx: 2,
          x: soundOuterX,
          y1: hipY,
          y2: kneeY,
          tickHalf: 14,
        );
        _drawBracket(
          canvas,
          fieldIdx: 3,
          x: soundInnerX,
          y1: kneeY,
          y2: floorY,
          tickHalf: 11,
        );
      case DiagramFamily.kafoOrthotic:
        _drawBracket(
          canvas,
          fieldIdx: 0,
          x: affOuterX,
          y1: ischY,
          y2: floorY,
          tickHalf: 14,
        );
        _drawBracket(
          canvas,
          fieldIdx: 1,
          x: affInnerX,
          y1: ischY,
          y2: kneeY,
          tickHalf: 11,
        );
        _drawBracket(
          canvas,
          fieldIdx: 2,
          x: soundInnerX,
          y1: kneeY,
          y2: floorY - 22,
          tickHalf: 11,
        );
        _drawBracket(
          canvas,
          fieldIdx: 3,
          x: soundOuterX,
          y1: kneeY,
          y2: floorY,
          tickHalf: 14,
        );
      case DiagramFamily.hkafoOrthotic:
        _drawBracket(
          canvas,
          fieldIdx: 0,
          x: affOuterX,
          y1: waistY + 6,
          y2: hipY,
          tickHalf: 14,
        );
        _drawBracket(
          canvas,
          fieldIdx: 1,
          x: affInnerX,
          y1: hipY,
          y2: kneeY,
          tickHalf: 11,
        );
        _drawBracket(
          canvas,
          fieldIdx: 2,
          x: soundInnerX,
          y1: kneeY,
          y2: floorY,
          tickHalf: 11,
        );
        _drawBracket(
          canvas,
          fieldIdx: 3,
          x: soundOuterX,
          y1: waistY + 6,
          y2: floorY,
          tickHalf: 14,
        );
      default:
        _drawBracket(
          canvas,
          fieldIdx: 0,
          x: soundOuterX,
          y1: waistY,
          y2: floorY,
          tickHalf: 15,
        );
        _drawBracket(
          canvas,
          fieldIdx: 1,
          x: soundInnerX,
          y1: kneeY,
          y2: floorY,
          tickHalf: 11,
        );
        _drawBracket(
          canvas,
          fieldIdx: 2,
          x: affOuterX,
          y1: waistY,
          y2: distalAffectedY,
          tickHalf: 15,
        );
        _drawBracket(
          canvas,
          fieldIdx: 3,
          x: affInnerX,
          y1: family == DiagramFamily.akProsthetic ? hipY : kneeY,
          y2: distalAffectedY,
          tickHalf: 11,
        );
    }

    _drawSideLabel(
      canvas,
      soundX,
      h - 16,
      isLeftAffected ? 'Sound (R)' : 'Sound (L)',
      false,
    );
    _drawSideLabel(
      canvas,
      affectedX,
      h - 16,
      isLeftAffected ? 'Affected (L)' : 'Affected (R)',
      true,
    );
  }

  void _paintUpperLimb(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double shoulderY = h * 0.25;
    final double elbowY = h * 0.49;
    final double wristY = h * 0.72;
    final double distalAffectedY = h * 0.63;
    final bool isAffectedIntact = family == DiagramFamily.upperLimbOrthotic;

    AnatomicalBonePaths.drawNaturalUpperLimbAnatomy(
      canvas,
      size: size,
      isLeftAffected: isLeftAffected,
      isAffectedIntact: isAffectedIntact,
      isDark: isDark,
      shoulderY: shoulderY,
      elbowY: elbowY,
      wristY: wristY,
      distalAffectedY: distalAffectedY,
    );

    final double armOffset = math.min(w * 0.17, 62.0) * 1.15;
    final double soundX = isLeftAffected ? cx + armOffset : cx - armOffset;
    final double affectedX = isLeftAffected ? cx - armOffset : cx + armOffset;

    final double soundOuterX = isLeftAffected ? w * 0.91 : w * 0.09;
    final double soundInnerX = isLeftAffected ? w * 0.80 : w * 0.20;
    final double affOuterX = isLeftAffected ? w * 0.09 : w * 0.91;
    final double affInnerX = isLeftAffected ? w * 0.20 : w * 0.80;

    if (isAffectedIntact) {
      _drawBracket(
        canvas,
        fieldIdx: 0,
        x: affOuterX,
        y1: shoulderY,
        y2: elbowY,
        tickHalf: 12,
      );
      _drawBracket(
        canvas,
        fieldIdx: 1,
        x: affInnerX,
        y1: elbowY,
        y2: wristY,
        tickHalf: 10,
      );
      _drawBracket(
        canvas,
        fieldIdx: 2,
        x: soundInnerX,
        y1: wristY,
        y2: wristY + 18,
        tickHalf: 9,
      );
      _drawBracket(
        canvas,
        fieldIdx: 3,
        x: soundOuterX,
        y1: wristY,
        y2: wristY + 34,
        tickHalf: 11,
      );
    } else {
      _drawBracket(
        canvas,
        fieldIdx: 0,
        x: soundOuterX,
        y1: shoulderY,
        y2: wristY + 30,
        tickHalf: 13,
      );
      _drawBracket(
        canvas,
        fieldIdx: 1,
        x: soundInnerX,
        y1: elbowY,
        y2: wristY,
        tickHalf: 10,
      );
      _drawBracket(
        canvas,
        fieldIdx: 2,
        x: affOuterX,
        y1: shoulderY,
        y2: distalAffectedY,
        tickHalf: 13,
      );
      _drawBracket(
        canvas,
        fieldIdx: 3,
        x: affInnerX,
        y1: elbowY,
        y2: distalAffectedY,
        tickHalf: 10,
      );
    }

    _drawSideLabel(
      canvas,
      soundX,
      h - 16,
      isLeftAffected ? 'Sound (R)' : 'Sound (L)',
      false,
    );
    _drawSideLabel(
      canvas,
      affectedX,
      h - 16,
      isLeftAffected ? 'Affected (L)' : 'Affected (R)',
      true,
    );
  }

  void _paintSpinal(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double c7Y = h * 0.15;
    final double axillaY = h * 0.28;
    final double iliacY = h * 0.68;
    final double pubisY = h * 0.80;

    AnatomicalBonePaths.drawCoronalScoliosisSpine(
      canvas,
      size: size,
      isDark: isDark,
      primaryCobbDeg: primaryCobbDeg,
    );

    _drawBracket(
      canvas,
      fieldIdx: 0,
      x: w * 0.13,
      y1: c7Y,
      y2: pubisY,
      tickHalf: 13,
    );
    _drawBracket(
      canvas,
      fieldIdx: 1,
      x: w * 0.23,
      y1: axillaY,
      y2: iliacY,
      tickHalf: 10,
    );
    _drawBracket(
      canvas,
      fieldIdx: 2,
      x: w * 0.87,
      y1: c7Y,
      y2: pubisY,
      tickHalf: 13,
    );
    _drawBracket(
      canvas,
      fieldIdx: 3,
      x: w * 0.77,
      y1: axillaY + 12,
      y2: pubisY,
      tickHalf: 10,
    );

    _drawSideLabel(canvas, w * 0.18, h - 16, 'Anterior', false);
    _drawSideLabel(canvas, w * 0.82, h - 16, 'Posterior', true);
  }

  @override
  bool shouldRepaint(covariant AnatomicalLongitudinalPainter oldDelegate) {
    return oldDelegate.family != family ||
        oldDelegate.isLeftAffected != isLeftAffected ||
        oldDelegate.activeFieldIndex != activeFieldIndex ||
        oldDelegate.filledIndices != filledIndices ||
        oldDelegate.isDark != isDark ||
        oldDelegate.primaryCobbDeg != primaryCobbDeg;
  }
}

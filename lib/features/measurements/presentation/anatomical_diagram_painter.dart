import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../shared/themes/app_colors.dart';
import '../../../shared/widgets/anatomical_bone_renderer.dart';
import '../domain/anatomical_diagram_models.dart';
import 'clinical_sheet_diagram_painter.dart';

/// Shared vendor-neutral clinical illustration palette.
class _DiagramPalette {
  static const Color meshLine = Color(0xFF64748B);
  static const Color activeForest = AppColors.primaryLight;
  static const Color activeMintDark = AppColors.primaryDark;
  static const Color landmarkDot = AppColors.lightTextPrimary;
  static const Color bracketLine = Color(0xFF334155);
}

/// High-detail anatomical horizontal wireframe + sculpted osteological
/// circumferential measurement diagram for tube-based P&O device levels.
///
/// Crucially enforces true skeletal anatomy:
/// - **AE / ED / Humeral (Sarmiento)**: **SINGLE humerus bone only** (zero radius/ulna!)
/// - **AK / KD**: **SINGLE femur bone only** (zero tibia/fibula; bulbous condyles on KD)
/// - **BK / Syme's**: tibia + fibula (zero foot; bulbous malleoli on Syme's)
/// - **BE / WD**: distal humerus + elbow + radius/ulna (zero hand)
/// - **AFO / KAFO / HKAFO / Caliper / KO / EO / WHO**: **intact foot / hand**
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

    canvas.save();
    if (isLeftSide) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }

    final Path silhouette = _buildSilhouettePath(w, limbMidY, maxHalfH);
    NaturalBoneRenderer.drawSculptedTissue(
      canvas,
      silhouette,
      bounds: silhouette.getBounds(),
      isDark: isDark,
      vertical: false,
    );

    _paintInternalAnatomy(canvas, w, limbMidY, maxHalfH);
    _paintWireframeMesh(canvas, w, limbMidY, maxHalfH, silhouette);

    canvas.restore();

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
        ..color = isActive || isFilled ? accentColor : idleRing
        ..strokeWidth = isActive ? 2.6 : (isFilled ? 1.8 : 1.0);
      final Rect ringRect = Rect.fromCenter(
        center: Offset(drawX, limbMidY),
        width: math.max(10.0, halfH * 0.25),
        height: halfH * 2,
      );
      canvas.drawArc(ringRect, -math.pi / 2, math.pi, false, ringPaint);
      canvas.drawArc(
        ringRect,
        math.pi / 2,
        math.pi,
        false,
        ringPaint
          ..color = ringPaint.color.withValues(alpha: isActive ? 0.55 : 0.24),
      );

      dotPaint.color =
          isActive || isFilled ? accentColor : _DiagramPalette.landmarkDot;
      canvas.drawCircle(
        Offset(drawX, bottomEdgeY),
        isActive ? 4.4 : 3.0,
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

      case DiagramFamily.symesProsthetic:
        // Bulbous distal ankle disarticulation end
        if (tFromProximal > 0.80) {
          final double u = ((tFromProximal - 0.80) / 0.20).clamp(0.0, 1.0);
          return maxHalfH *
              (0.64 + 0.10 * math.sin(u * math.pi)) *
              math.sqrt(math.max(0.10, 1.0 - u * u * 0.72));
        }
        final double calf =
            0.12 * math.sin(((tFromProximal * 1.15).clamp(0.0, 1.0)) * math.pi);
        return maxHalfH * (0.88 - (0.34 * tFromProximal) + calf);

      case DiagramFamily.akProsthetic:
        if (tFromProximal > 0.86) {
          final double u = ((tFromProximal - 0.86) / 0.14).clamp(0.0, 1.0);
          return maxHalfH * 0.58 * math.sqrt(math.max(0.06, 1.0 - u * u));
        }
        final double quadCurve = 0.06 * math.sin(tFromProximal * math.pi);
        return maxHalfH * (1.03 - (0.46 * tFromProximal) + quadCurve);

      case DiagramFamily.kdProsthetic:
        if (tFromProximal > 0.82) {
          final double u = ((tFromProximal - 0.82) / 0.18).clamp(0.0, 1.0);
          return maxHalfH *
              (0.72 + 0.08 * math.sin(u * math.pi)) *
              math.sqrt(math.max(0.12, 1.0 - u * u * 0.65));
        }
        return maxHalfH * (1.00 - (0.34 * tFromProximal));

      case DiagramFamily.aeProsthetic:
      case DiagramFamily.edProsthetic:
      case DiagramFamily.humeralOrthotic:
        if (tFromProximal > 0.84 && family != DiagramFamily.humeralOrthotic) {
          final double u = ((tFromProximal - 0.84) / 0.16).clamp(0.0, 1.0);
          final double endFactor =
              family == DiagramFamily.edProsthetic ? 0.68 : 0.56;
          return maxHalfH * endFactor * math.sqrt(math.max(0.08, 1.0 - u * u));
        }
        return maxHalfH *
            (0.84 -
                (0.20 * tFromProximal) +
                0.10 * math.sin(tFromProximal * math.pi));

      case DiagramFamily.beProsthetic:
      case DiagramFamily.wdProsthetic:
        if (tFromProximal > 0.86 && family == DiagramFamily.beProsthetic) {
          final double u = ((tFromProximal - 0.86) / 0.14).clamp(0.0, 1.0);
          return maxHalfH * 0.54 * math.sqrt(math.max(0.06, 1.0 - u * u));
        }
        return maxHalfH *
            (0.82 -
                (0.32 * tFromProximal) +
                0.08 * math.sin(tFromProximal * math.pi * 1.15));

      case DiagramFamily.eoEwhoOrthotic:
      case DiagramFamily.whoWoOrthotic:
        if (tFromProximal > 0.82) {
          final double u = (tFromProximal - 0.82) / 0.18;
          return maxHalfH * (0.46 + 0.14 * math.sin(u * math.pi));
        }
        final double bicep = 0.08 * math.sin(tFromProximal * math.pi * 1.9);
        return maxHalfH * (0.82 - (0.34 * tFromProximal) + bicep);

      case DiagramFamily.afoOrthotic:
        final double calf =
            0.14 * math.sin(((tFromProximal * 1.2).clamp(0.0, 1.0)) * math.pi);
        return maxHalfH * (0.82 - (0.28 * tFromProximal) + calf);

      case DiagramFamily.koOrthotic:
        final double knee =
            0.09 * math.exp(-math.pow((tFromProximal - 0.5) / 0.18, 2));
        return maxHalfH * (0.94 - (0.20 * tFromProximal) + knee);

      case DiagramFamily.kafoOrthotic:
      case DiagramFamily.caliperOrthotic:
        final double calf =
            0.07 * math.exp(-math.pow((tFromProximal - 0.72) / 0.14, 2));
        return maxHalfH * (0.98 - (0.48 * tFromProximal) + calf);

      case DiagramFamily.hkafoOrthotic:
        final double pelv =
            0.12 * math.exp(-math.pow((tFromProximal - 0.12) / 0.14, 2));
        return maxHalfH * (0.94 - (0.46 * tFromProximal) + pelv);

      default:
        return maxHalfH * 0.74;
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
          Offset(w * 0.13, midY + maxHalfH * 0.01),
          3.4,
          dotPaint,
        );

      case DiagramFamily.symesProsthetic:
        AnatomicalBonePaths.drawHorizontalTibia(
          canvas,
          proximalX: w * 0.89,
          distalX: w * 0.16,
          midY: midY + maxHalfH * 0.04,
          maxHalfH: maxHalfH,
          isDark: isDark,
          truncated: false,
        );
        AnatomicalBonePaths.drawHorizontalFibula(
          canvas,
          proximalX: w * 0.82,
          distalX: w * 0.18,
          y: midY - maxHalfH * 0.28,
          maxHalfH: maxHalfH,
          isDark: isDark,
        );
        canvas.drawCircle(Offset(w * 0.15, midY), 3.6, dotPaint);

      case DiagramFamily.akProsthetic:
      case DiagramFamily.kdProsthetic:
        _drawHemipelvisStub(canvas, w, midY, maxHalfH);
        AnatomicalBonePaths.drawHorizontalProximalFemur(
          canvas,
          headX: w * 0.80,
          distalX: family == DiagramFamily.kdProsthetic ? w * 0.14 : w * 0.18,
          midY: midY,
          maxHalfH: maxHalfH,
          isDark: isDark,
        );
        canvas.drawCircle(
          Offset(w * 0.78, midY + maxHalfH * 0.38),
          3.4,
          dotPaint,
        );
        canvas.drawCircle(Offset(w * 0.14, midY), 3.4, dotPaint);

      // CRITICAL FIX: AE, ED, and Humeral cuff draw ONE SINGLE HUMERUS BONE ONLY!
      case DiagramFamily.aeProsthetic:
      case DiagramFamily.edProsthetic:
      case DiagramFamily.humeralOrthotic:
        AnatomicalBonePaths.drawHorizontalSingleHumerus(
          canvas,
          proximalX: w * 0.88,
          distalX: w * 0.16,
          midY: midY,
          maxHalfH: maxHalfH,
          isDark: isDark,
          bulbousEpicondyles: family == DiagramFamily.edProsthetic,
        );
        canvas.drawCircle(Offset(w * 0.83, midY), 3.4, dotPaint);
        canvas.drawCircle(Offset(w * 0.16, midY), 3.4, dotPaint);

      case DiagramFamily.beProsthetic:
      case DiagramFamily.wdProsthetic:
        AnatomicalBonePaths.drawHorizontalUpperLimb(
          canvas,
          proximalX: w * 0.90,
          elbowX: w * 0.62,
          distalX: family == DiagramFamily.wdProsthetic ? w * 0.13 : w * 0.18,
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

      case DiagramFamily.eoEwhoOrthotic:
      case DiagramFamily.whoWoOrthotic:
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
        canvas.drawCircle(Offset(w * 0.28, midY), 3.0, dotPaint);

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
      case DiagramFamily.caliperOrthotic:
      case DiagramFamily.hkafoOrthotic:
        _drawHemipelvisStub(
          canvas,
          w,
          midY,
          family == DiagramFamily.hkafoOrthotic ? maxHalfH * 1.05 : maxHalfH,
        );
        AnatomicalBonePaths.drawHorizontalProximalFemur(
          canvas,
          headX: w * 0.82,
          distalX: w * 0.51,
          midY: midY,
          maxHalfH: maxHalfH * 0.90,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawPatella(
          canvas,
          center: Offset(w * 0.50, midY - maxHalfH * 0.33),
          radius: maxHalfH * 0.12,
          isDark: isDark,
        );
        AnatomicalBonePaths.drawHorizontalTibia(
          canvas,
          proximalX: w * 0.48,
          distalX: w * 0.21,
          midY: midY + maxHalfH * 0.02,
          maxHalfH: maxHalfH * 0.84,
          isDark: isDark,
          truncated: false,
        );
        AnatomicalBonePaths.drawHorizontalFibula(
          canvas,
          proximalX: w * 0.45,
          distalX: w * 0.21,
          y: midY - maxHalfH * 0.22,
          maxHalfH: maxHalfH * 0.80,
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

      default:
        break;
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
/// orthoses (TLSO / LSO / SIO / Boston / scoliosis braces).
class TransverseSpinalDiagramPainter extends CustomPainter {
  const TransverseSpinalDiagramPainter({
    required this.level,
    required this.isDark,
    required this.activeMetric,
    this.showScoliosisVectors = true,
  });

  final TransverseSpinalLevel level;
  final bool isDark;
  final int? activeMetric;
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

/// Technical clinical line-art longitudinal / reference diagram painter
/// delegating cleanly to [ClinicalSheetDiagramPainter] across all 31 families.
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
    ClinicalSheetDiagramPainter(
      family: family,
      isLeftAffected: isLeftAffected,
      isDark: isDark,
      activeFieldIndex: activeFieldIndex,
      filledIndices: filledIndices,
      primaryCobbDeg: primaryCobbDeg,
    ).paint(canvas, size);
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

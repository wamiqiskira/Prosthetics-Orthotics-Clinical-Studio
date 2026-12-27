import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../shared/themes/app_colors.dart';
import '../domain/anatomical_diagram_models.dart';

/// Clean technical clinical line-art painter matching standardized P&O
/// measurement reference sheets across all 31 supported device models.
///
/// Visual language:
/// - High-contrast anatomical outlines (`#0F172A` light / `#E2E8F0` dark)
/// - Dashed-oval **Circumference (Tape)** loops with curved wrap arrowheads
/// - Straight double-ended **Height / Length** arrows with witness bars
/// - Short **M-L / A-P Caliper** width arrows
/// - Selective osteological reference landmarks (bony pelvis on HD/LSO/SIO,
///   single humerus on AE/ED/HO, plantar arch on FO/Partial Foot, Cobb spine
///   on TLSO/Scoliosis)
class ClinicalSheetDiagramPainter extends CustomPainter {
  const ClinicalSheetDiagramPainter({
    required this.family,
    required this.isLeftAffected,
    required this.isDark,
    this.activeFieldIndex,
    this.filledIndices = const <int>{},
    this.primaryCobbDeg,
  });

  final DiagramFamily family;
  final bool isLeftAffected;
  final bool isDark;
  final int? activeFieldIndex;
  final Set<int> filledIndices;
  final double? primaryCobbDeg;

  Color get _ink => isDark ? const Color(0xFFE2E8F0) : const Color(0xFF0F172A);
  Color get _mutedInk =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  Color get _tissueFill =>
      isDark
          ? const Color(0xFF334155).withValues(alpha: 0.24)
          : const Color(0xFFF1F5F9);
  Color get _boneFill =>
      isDark
          ? const Color(0xFFCBD5E1).withValues(alpha: 0.14)
          : const Color(0xFFFAF6EE);
  Color get _boneStroke =>
      isDark
          ? const Color(0xFFD6CBB8).withValues(alpha: 0.65)
          : const Color(0xFF786955).withValues(alpha: 0.72);
  Color get _measureBlue =>
      isDark ? AppColors.secondaryDark : const Color(0xFF1D4ED8);
  Color get _accent => isDark ? AppColors.primaryDark : AppColors.primaryLight;

  Color _colorFor(int? idx) {
    if (idx != null && activeFieldIndex == idx) return _accent;
    if (idx != null && filledIndices.contains(idx)) return _accent;
    return _measureBlue;
  }

  @override
  void paint(Canvas canvas, Size size) {
    switch (family) {
      // Lower Limb Prosthetics (6)
      case DiagramFamily.hipDisarticulationProsthetic:
        _paintHipDisarticulation(canvas, size);
      case DiagramFamily.akProsthetic:
        _paintAkProsthetic(canvas, size);
      case DiagramFamily.kdProsthetic:
        _paintKdProsthetic(canvas, size);
      case DiagramFamily.bkProsthetic:
        _paintBkProsthetic(canvas, size);
      case DiagramFamily.symesProsthetic:
        _paintSymesProsthetic(canvas, size);
      case DiagramFamily.partialFootProsthetic:
        _paintPartialFootProsthetic(canvas, size);

      // Upper Limb Prosthetics (7)
      case DiagramFamily.shoulderDisarticulationProsthetic:
        _paintShoulderDisarticulation(canvas, size);
      case DiagramFamily.aeProsthetic:
        _paintAeProsthetic(canvas, size);
      case DiagramFamily.edProsthetic:
        _paintEdProsthetic(canvas, size);
      case DiagramFamily.beProsthetic:
        _paintBeProsthetic(canvas, size);
      case DiagramFamily.wdProsthetic:
        _paintWdProsthetic(canvas, size);
      case DiagramFamily.partialHandProsthetic:
        _paintPartialHandProsthetic(canvas, size);
      case DiagramFamily.fingerThumbProsthetic:
        _paintFingerThumbProsthetic(canvas, size);

      // Lower Limb Orthotics (8)
      case DiagramFamily.hkafoOrthotic:
        _paintHkafo(canvas, size);
      case DiagramFamily.kafoOrthotic:
        _paintKafo(canvas, size);
      case DiagramFamily.caliperOrthotic:
        _paintCaliper(canvas, size);
      case DiagramFamily.koOrthotic:
        _paintKo(canvas, size);
      case DiagramFamily.afoOrthotic:
        _paintAfo(canvas, size);
      case DiagramFamily.smoOrthotic:
        _paintSmo(canvas, size);
      case DiagramFamily.foInsoleOrthotic:
        _paintFoInsole(canvas, size);
      case DiagramFamily.ctevBootsBarOrthotic:
        _paintCtevBootsBar(canvas, size);

      // Upper Limb Orthotics (5)
      case DiagramFamily.soSewhoOrthotic:
        _paintSoSewho(canvas, size);
      case DiagramFamily.humeralOrthotic:
        _paintHumeralOrthotic(canvas, size);
      case DiagramFamily.eoEwhoOrthotic:
        _paintEoEwho(canvas, size);
      case DiagramFamily.whoWoOrthotic:
        _paintWhoWo(canvas, size);
      case DiagramFamily.handFingerOrthotic:
        _paintHandFingerOrthotic(canvas, size);

      // Spinal Orthotics (5)
      case DiagramFamily.cervicalOrthotic:
        _paintCervicalOrthotic(canvas, size);
      case DiagramFamily.ctoOrthotic:
        _paintCtoOrthotic(canvas, size);
      case DiagramFamily.spinalOrthotic:
        _paintTlsoScoliosis(canvas, size);
      case DiagramFamily.lsoSioOrthotic:
        _paintLsoSio(canvas, size);
      case DiagramFamily.haloVestOrthotic:
        _paintHaloVest(canvas, size);
    }
  }

  // ===========================================================================
  // SHARED TECHNICAL ANNOTATION PRIMITIVES
  // ===========================================================================

  Paint get _linePaint =>
      Paint()
        ..color = _ink
        ..strokeWidth = 1.65
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

  Paint get _fillPaint =>
      Paint()
        ..color = _tissueFill
        ..style = PaintingStyle.fill;

  Paint get _boneLinePaint =>
      Paint()
        ..color = _boneStroke
        ..strokeWidth = 1.15
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

  Paint get _boneFillPaint =>
      Paint()
        ..color = _boneFill
        ..style = PaintingStyle.fill;

  void _fillAndStroke(Canvas canvas, Path path, {bool subtle = false}) {
    canvas.drawPath(
      path,
      Paint()
        ..color = subtle ? _tissueFill.withValues(alpha: 0.14) : _tissueFill
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      subtle
          ? (Paint()
            ..color = _mutedInk.withValues(alpha: 0.65)
            ..strokeWidth = 1.25
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke)
          : _linePaint,
    );
  }

  /// Dashed oval circumference loop with curved front wrap arrows.
  void _drawCircLoop(
    Canvas canvas, {
    required Offset center,
    required double rx,
    required double ry,
    int? fieldIdx,
    String? label,
    bool labelRight = true,
  }) {
    final Color c = _colorFor(fieldIdx);
    final bool active = fieldIdx != null && activeFieldIndex == fieldIdx;
    final Paint solid =
        Paint()
          ..color = c
          ..strokeWidth = active ? 2.1 : 1.45
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
    final Paint dashed =
        Paint()
          ..color = c.withValues(alpha: 0.72)
          ..strokeWidth = active ? 1.5 : 1.1
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

    // Back arc (dashed)
    final Rect oval = Rect.fromCenter(
      center: center,
      width: rx * 2,
      height: ry * 2,
    );
    const int dashes = 8;
    for (int i = 0; i < dashes; i++) {
      final double start = math.pi + (i / dashes) * math.pi;
      canvas.drawArc(oval, start, (math.pi / dashes) * 0.58, false, dashed);
    }

    // Front arc (solid)
    canvas.drawArc(oval, 0.12, math.pi - 0.24, false, solid);

    // Arrowhead at bottom center pointing right
    _drawArrowHead(
      canvas,
      Offset(center.dx + 4, center.dy + ry - 0.2),
      const Offset(1, 0),
      c,
      size: 5.0,
    );

    if (label != null && label.isNotEmpty) {
      final double lx = labelRight ? center.dx + rx + 8 : center.dx - rx - 8;
      _drawText(
        canvas,
        label,
        Offset(lx, center.dy),
        color: active ? _accent : _ink,
        alignRight: !labelRight,
        fontSize: 9.0,
        bold: active,
      );
    }
  }

  /// Straight double-ended dimension arrow with perpendicular witness ticks.
  void _drawDimArrow(
    Canvas canvas, {
    required Offset p1,
    required Offset p2,
    int? fieldIdx,
    double tickHalf = 8.0,
    String? label,
    double labelSide = -1.0, // -1 left/up, +1 right/down
    Offset? witnessTo1,
    Offset? witnessTo2,
  }) {
    final Color c = _colorFor(fieldIdx);
    final bool active = fieldIdx != null && activeFieldIndex == fieldIdx;
    final Paint p =
        Paint()
          ..color = c
          ..strokeWidth = active ? 2.1 : 1.35
          ..strokeCap = StrokeCap.round;

    final Offset delta = p2 - p1;
    final double len = delta.distance;
    if (len < 1) return;
    final Offset dir = delta / len;
    final Offset perp = Offset(-dir.dy, dir.dx);

    // Optional faint witness extension lines toward anatomy
    final Paint witness =
        Paint()
          ..color = _mutedInk.withValues(alpha: 0.42)
          ..strokeWidth = 0.85;
    if (witnessTo1 != null) {
      canvas.drawLine(p1, witnessTo1, witness);
    } else {
      canvas.drawLine(p1 - perp * tickHalf, p1 + perp * tickHalf, p);
    }
    if (witnessTo2 != null) {
      canvas.drawLine(p2, witnessTo2, witness);
    } else {
      canvas.drawLine(p2 - perp * tickHalf, p2 + perp * tickHalf, p);
    }

    canvas.drawLine(p1, p2, p);
    _drawArrowHead(canvas, p1, -dir, c, size: 5.5);
    _drawArrowHead(canvas, p2, dir, c, size: 5.5);

    if (label != null && label.isNotEmpty) {
      final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
      final bool isVert = delta.dy.abs() > delta.dx.abs();
      if (isVert) {
        _drawText(
          canvas,
          label,
          Offset(mid.dx + labelSide * 7, mid.dy),
          color: active ? _accent : _ink,
          alignRight: labelSide < 0,
          fontSize: 8.6,
          bold: active,
          maxWidth: 74,
        );
      } else {
        _drawText(
          canvas,
          label,
          Offset(mid.dx, mid.dy + labelSide * 10),
          color: active ? _accent : _ink,
          center: true,
          fontSize: 8.6,
          bold: active,
          maxWidth: 96,
        );
      }
    }
  }

  /// Short horizontal M-L caliper double-arrow between two points.
  void _drawCaliper(
    Canvas canvas, {
    required Offset p1,
    required Offset p2,
    int? fieldIdx,
    String? label,
  }) {
    _drawDimArrow(
      canvas,
      p1: p1,
      p2: p2,
      fieldIdx: fieldIdx,
      tickHalf: 5.0,
      label: label,
      labelSide: 1.0,
    );
  }

  void _drawArrowHead(
    Canvas canvas,
    Offset tip,
    Offset dir,
    Color color, {
    double size = 5.5,
  }) {
    final Offset perp = Offset(-dir.dy, dir.dx);
    final Path tri =
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(
            tip.dx - dir.dx * size + perp.dx * (size * 0.55),
            tip.dy - dir.dy * size + perp.dy * (size * 0.55),
          )
          ..lineTo(
            tip.dx - dir.dx * size - perp.dx * (size * 0.55),
            tip.dy - dir.dy * size - perp.dy * (size * 0.55),
          )
          ..close();
    canvas.drawPath(tri, Paint()..color = color);
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset pos, {
    required Color color,
    bool alignRight = false,
    bool center = false,
    double fontSize = 8.8,
    bool bold = false,
    double maxWidth = 84,
  }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          color: color,
          height: 1.08,
        ),
      ),
      textAlign:
          center
              ? TextAlign.center
              : alignRight
              ? TextAlign.right
              : TextAlign.left,
      maxLines: 2,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    final double dx =
        center
            ? pos.dx - tp.width / 2
            : alignRight
            ? pos.dx - tp.width
            : pos.dx;
    tp.paint(canvas, Offset(dx, pos.dy - tp.height / 2));
  }

  void _drawSideCaption(
    Canvas canvas,
    double x,
    double y,
    String text,
    bool aff,
  ) {
    _drawText(
      canvas,
      text,
      Offset(x, y),
      color: aff ? _accent : _mutedInk,
      center: true,
      fontSize: 9.2,
      bold: aff,
      maxWidth: 96,
    );
  }

  // Reusable clean bony pelvis line-art (iliac wings + sacrum + obturator rings)
  void _drawPelvicRing(Canvas canvas, Offset c, double w, double h) {
    // Iliac wings
    final Path wing =
        Path()
          ..moveTo(c.dx - w * 0.46, c.dy - h * 0.16)
          ..cubicTo(
            c.dx - w * 0.48,
            c.dy - h * 0.56,
            c.dx - w * 0.16,
            c.dy - h * 0.54,
            c.dx - w * 0.08,
            c.dy - h * 0.18,
          )
          ..quadraticBezierTo(
            c.dx,
            c.dy - h * 0.24,
            c.dx + w * 0.08,
            c.dy - h * 0.18,
          )
          ..cubicTo(
            c.dx + w * 0.16,
            c.dy - h * 0.54,
            c.dx + w * 0.48,
            c.dy - h * 0.56,
            c.dx + w * 0.46,
            c.dy - h * 0.16,
          )
          ..cubicTo(
            c.dx + w * 0.42,
            c.dy + h * 0.22,
            c.dx + w * 0.28,
            c.dy + h * 0.44,
            c.dx + w * 0.04,
            c.dy + h * 0.42,
          )
          ..quadraticBezierTo(
            c.dx,
            c.dy + h * 0.48,
            c.dx - w * 0.04,
            c.dy + h * 0.42,
          )
          ..cubicTo(
            c.dx - w * 0.28,
            c.dy + h * 0.44,
            c.dx - w * 0.42,
            c.dy + h * 0.22,
            c.dx - w * 0.46,
            c.dy - h * 0.16,
          )
          ..close();
    canvas.drawPath(wing, _boneFillPaint);
    canvas.drawPath(wing, _boneLinePaint);

    // Pelvic inlet + obturator foramina
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy + h * 0.04),
        width: w * 0.34,
        height: h * 0.30,
      ),
      _boneLinePaint,
    );
    for (final double s in const <double>[-1, 1]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(c.dx + s * w * 0.17, c.dy + h * 0.26),
          width: w * 0.15,
          height: h * 0.14,
        ),
        _boneLinePaint,
      );
    }
    // Sacral midline dots
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(c.dx, c.dy - h * 0.18 + i * h * 0.07),
        1.1,
        _boneLinePaint,
      );
    }
  }

  // Reusable clean anterior torso outline (head + neck + shoulders + waist + legs top)
  void _drawTorsoBase(
    Canvas canvas, {
    required double cx,
    required double headTopY,
    required double shoulderY,
    required double waistY,
    required double hipY,
    required double halfShoulder,
    bool showHead = false,
    bool drawLeftArm = false,
    bool drawRightArm = false,
    bool drawLeftForearm = true,
    bool drawRightForearm = true,
    bool drawLeftHand = true,
    bool drawRightHand = true,
    double armLength = 140,
  }) {
    if (showHead) {
      final Rect head = Rect.fromCenter(
        center: Offset(cx, headTopY + 22),
        width: 34,
        height: 44,
      );
      canvas.drawOval(head, _fillPaint);
      canvas.drawOval(head, _linePaint);
    }

    // Neck + shoulders + trunk
    final double neckY = shoulderY - 14;
    final Path trunk =
        Path()
          ..moveTo(cx - 12, neckY)
          ..quadraticBezierTo(
            cx - 18,
            shoulderY - 5,
            cx - halfShoulder,
            shoulderY + 6,
          )
          ..lineTo(cx - halfShoulder * 0.80, waistY)
          ..quadraticBezierTo(
            cx - halfShoulder * 0.88,
            hipY - 12,
            cx - halfShoulder * 0.84,
            hipY + 18,
          )
          ..lineTo(cx + halfShoulder * 0.84, hipY + 18)
          ..quadraticBezierTo(
            cx + halfShoulder * 0.88,
            hipY - 12,
            cx + halfShoulder * 0.80,
            waistY,
          )
          ..lineTo(cx + halfShoulder, shoulderY + 6)
          ..quadraticBezierTo(cx + 18, shoulderY - 5, cx + 12, neckY);
    _fillAndStroke(canvas, trunk);

    // Subtle clavicle + sternum notch ticks
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, shoulderY + 2), width: 14, height: 8),
      0.2,
      math.pi - 0.4,
      false,
      _boneLinePaint,
    );
    canvas.drawCircle(
      Offset(cx, waistY + 4),
      1.6,
      Paint()..color = _mutedInk.withValues(alpha: 0.5),
    );

    void drawArm(double sign, bool includeForearm, bool includeHand) {
      final double sx = cx + sign * (halfShoulder - 2);
      final double ex = cx + sign * (halfShoulder + 12);
      final double elbowY = shoulderY + armLength * 0.46;
      final double wx = cx + sign * (halfShoulder + 18);
      final double wristY = shoulderY + armLength * 0.84;
      final double handTipY = shoulderY + armLength * 1.06;

      final Path arm = Path()..moveTo(sx, shoulderY + 4);
      if (includeForearm) {
        arm
          ..lineTo(ex + sign * 9, elbowY)
          ..lineTo(wx + sign * 7, wristY);
        if (includeHand) {
          arm
            ..lineTo(wx + sign * 9, handTipY - 4)
            ..quadraticBezierTo(
              wx + sign * 2,
              handTipY + 4,
              wx - sign * 8,
              handTipY - 6,
            )
            ..lineTo(wx - sign * 7, wristY);
        } else {
          arm.quadraticBezierTo(wx, wristY + 10, wx - sign * 7, wristY);
        }
        arm
          ..lineTo(ex - sign * 8, elbowY)
          ..lineTo(cx + sign * (halfShoulder * 0.78), shoulderY + 24);
      } else {
        // Upper arm only (rounded transhumeral / elbow stump)
        arm
          ..lineTo(ex + sign * 8, elbowY - 6)
          ..quadraticBezierTo(
            ex - sign * 1,
            elbowY + 12,
            ex - sign * 10,
            elbowY - 6,
          )
          ..lineTo(cx + sign * (halfShoulder * 0.78), shoulderY + 24);
      }
      arm.close();
      _fillAndStroke(canvas, arm);
    }

    if (drawLeftArm) drawArm(-1, drawLeftForearm, drawLeftHand);
    if (drawRightArm) drawArm(1, drawRightForearm, drawRightHand);
  }

  // Reusable clean standing anterior leg with optional foot
  void _drawStandingLeg(
    Canvas canvas, {
    required double x,
    required double hipY,
    required double kneeY,
    required double ankleY,
    required double floorY,
    required double thighHalfW,
    required bool isLeft,
    bool showFoot = true,
    double? truncateY,
    bool bulbousEnd = false,
  }) {
    final double s = isLeft ? -1 : 1;
    final double endY = truncateY ?? ankleY;
    final double kneeW = thighHalfW * 0.68;
    final double ankleW = thighHalfW * 0.44;
    final Path leg = Path()..moveTo(x - thighHalfW, hipY);

    if (endY <= kneeY + 4) {
      // AK / KD
      final double endW = bulbousEnd ? kneeW * 1.12 : kneeW * 0.90;
      leg
        ..quadraticBezierTo(
          x - thighHalfW * 0.92,
          (hipY + endY) / 2,
          x - endW,
          endY - 8,
        )
        ..cubicTo(x - endW, endY + 12, x + endW, endY + 12, x + endW, endY - 8)
        ..quadraticBezierTo(
          x + thighHalfW * 0.92,
          (hipY + endY) / 2,
          x + thighHalfW,
          hipY,
        )
        ..close();
    } else {
      final double calfW = thighHalfW * 0.76;
      final double calfY = kneeY + (ankleY - kneeY) * 0.34;
      leg
        ..quadraticBezierTo(
          x - thighHalfW * 0.90,
          (hipY + kneeY) / 2,
          x - kneeW,
          kneeY,
        )
        ..quadraticBezierTo(
          x - calfW,
          calfY,
          x - (bulbousEnd ? ankleW * 1.32 : ankleW),
          endY - (truncateY != null ? 8 : 0),
        );
      if (truncateY != null) {
        final double bw = bulbousEnd ? ankleW * 1.32 : ankleW * 1.05;
        leg.cubicTo(x - bw, endY + 12, x + bw, endY + 12, x + bw, endY - 8);
      } else if (showFoot) {
        leg
          ..lineTo(x + s * ankleW * 0.85 - s * 14, floorY - 4)
          ..quadraticBezierTo(
            x + s * 6,
            floorY + 3,
            x + s * ankleW * 1.4,
            floorY - 3,
          )
          ..lineTo(x + ankleW, endY);
      } else {
        leg.lineTo(x + ankleW, endY);
      }
      leg
        ..quadraticBezierTo(x + calfW, calfY, x + kneeW, kneeY)
        ..quadraticBezierTo(
          x + thighHalfW * 0.90,
          (hipY + kneeY) / 2,
          x + thighHalfW,
          hipY,
        )
        ..close();
    }
    _fillAndStroke(canvas, leg);

    // Subtle knee cap & patellar line cues when knee is intact
    if (endY > kneeY + 8 || bulbousEnd) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(x, kneeY - 2),
          width: kneeW * 0.85,
          height: 10,
        ),
        0.3,
        math.pi - 0.6,
        false,
        _boneLinePaint,
      );
    }
  }

  // Reusable plantar footprint (for FO / Partial Foot / CTEV)
  void _drawPlantarFoot(
    Canvas canvas, {
    required Offset center,
    required double length,
    required double width,
    bool isRight = true,
    bool amputateForefoot = false,
  }) {
    final double s = isRight ? 1 : -1;
    final double top = center.dy - length / 2;
    final double bot = center.dy + length / 2;
    final double footTop = amputateForefoot ? top + length * 0.34 : top;

    final Path foot =
        Path()
          ..moveTo(center.dx - s * width * 0.28, bot)
          ..cubicTo(
            center.dx - s * width * 0.42,
            bot - length * 0.25,
            center.dx - s * width * 0.30,
            center.dy,
            center.dx - s * width * 0.46,
            footTop + 14,
          )
          ..cubicTo(
            center.dx - s * width * 0.52,
            footTop,
            center.dx + s * width * 0.48,
            footTop - 6,
            center.dx + s * width * 0.46,
            footTop + 20,
          )
          ..cubicTo(
            center.dx + s * width * 0.42,
            center.dy + length * 0.14,
            center.dx + s * width * 0.36,
            bot - 6,
            center.dx - s * width * 0.28,
            bot,
          )
          ..close();
    _fillAndStroke(canvas, foot);

    if (!amputateForefoot) {
      // 5 clean toe ovals
      const List<double> tx = <double>[0.26, 0.04, -0.14, -0.30, -0.43];
      const List<double> tr = <double>[0.14, 0.10, 0.09, 0.08, 0.065];
      const List<double> ty = <double>[0.0, -0.02, 0.02, 0.07, 0.14];
      for (int i = 0; i < 5; i++) {
        final Rect toe = Rect.fromCenter(
          center: Offset(
            center.dx + s * width * tx[i],
            top + length * ty[i] - 4,
          ),
          width: width * tr[i] * 1.4,
          height: width * tr[i] * 1.8,
        );
        canvas.drawOval(toe, _fillPaint);
        canvas.drawOval(toe, _linePaint);
      }
    }
  }

  // Reusable open dorsal hand (optionally with one amputated digit stump)
  void _drawHand(
    Canvas canvas, {
    required Offset wristCenter,
    required double scale,
    required bool isRight,
    bool amputateMiddleFinger = false,
    bool partialHandOnly = false,
  }) {
    final double s = isRight ? 1 : -1;
    final double palmW = 34 * scale;
    final double palmH = 40 * scale;
    final double palmTop = wristCenter.dy - palmH;

    final Path palm =
        Path()
          ..moveTo(wristCenter.dx - palmW * 0.34, wristCenter.dy + 18 * scale)
          ..lineTo(wristCenter.dx - palmW * 0.38, wristCenter.dy)
          ..quadraticBezierTo(
            wristCenter.dx - palmW * 0.56,
            palmTop + palmH * 0.45,
            wristCenter.dx - palmW * 0.46,
            palmTop + (partialHandOnly ? 14 * scale : 0),
          )
          ..quadraticBezierTo(
            wristCenter.dx,
            palmTop - (partialHandOnly ? 2 * scale : 6 * scale),
            wristCenter.dx + palmW * 0.46,
            palmTop + (partialHandOnly ? 10 * scale : 2 * scale),
          )
          ..quadraticBezierTo(
            wristCenter.dx + palmW * 0.54,
            palmTop + palmH * 0.50,
            wristCenter.dx + palmW * 0.38,
            wristCenter.dy,
          )
          ..lineTo(wristCenter.dx + palmW * 0.34, wristCenter.dy + 18 * scale);
    _fillAndStroke(canvas, palm);

    if (partialHandOnly) return;

    // Thumb
    final Path thumb =
        Path()
          ..moveTo(wristCenter.dx - s * palmW * 0.44, palmTop + palmH * 0.62)
          ..quadraticBezierTo(
            wristCenter.dx - s * palmW * 0.94,
            palmTop + palmH * 0.34,
            wristCenter.dx - s * palmW * 0.86,
            palmTop + palmH * 0.04,
          )
          ..quadraticBezierTo(
            wristCenter.dx - s * palmW * 0.72,
            palmTop - palmH * 0.02,
            wristCenter.dx - s * palmW * 0.60,
            palmTop + palmH * 0.14,
          )
          ..lineTo(wristCenter.dx - s * palmW * 0.40, palmTop + palmH * 0.40);
    _fillAndStroke(canvas, thumb);

    // 4 fingers (index, middle, ring, pinky)
    const List<double> fx = <double>[-0.30, -0.08, 0.14, 0.34];
    const List<double> fl = <double>[40, 46, 41, 31];
    for (int i = 0; i < 4; i++) {
      final double fcx = wristCenter.dx + s * palmW * fx[i];
      final double base = palmTop + 2 * scale;
      final double len =
          (amputateMiddleFinger && i == 1) ? 16 * scale : fl[i] * scale;
      final RRect finger = RRect.fromRectAndRadius(
        Rect.fromLTRB(
          fcx - 5.2 * scale,
          base - len,
          fcx + 5.2 * scale,
          base + 2,
        ),
        Radius.circular(5.2 * scale),
      );
      canvas.drawRRect(finger, _fillPaint);
      canvas.drawRRect(finger, _linePaint);
    }
  }

  // ===========================================================================
  // 1. LOWER LIMB PROSTHETICS (6)
  // ===========================================================================

  void _paintHipDisarticulation(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double waistY = size.height * 0.14;
    final double hipY = size.height * 0.34;
    final double floorY = size.height * 0.86;
    final double s = isLeftAffected ? -1 : 1;
    final double soundX = cx - s * 32;

    // Waist/trunk top + intact sound leg (ZERO affected thigh!)
    final Path pelvisOutline =
        Path()
          ..moveTo(cx - 52, waistY - 14)
          ..lineTo(cx - 56, hipY - 4)
          ..quadraticBezierTo(cx - 56, hipY + 26, cx, hipY + 22)
          ..quadraticBezierTo(cx + 56, hipY + 26, cx + 56, hipY - 4)
          ..lineTo(cx + 52, waistY - 14);
    _fillAndStroke(canvas, pelvisOutline);

    // Bony pelvic ring reference inside
    _drawPelvicRing(canvas, Offset(cx, hipY - 14), 86, 56);

    // ONE sound leg only
    _drawStandingLeg(
      canvas,
      x: soundX,
      hipY: hipY + 14,
      kneeY: size.height * 0.60,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 20,
      isLeft: !isLeftAffected,
      showFoot: true,
    );

    _drawCircLoop(
      canvas,
      center: Offset(cx, waistY + 10),
      rx: 56,
      ry: 10,
      label: 'Waist',
      labelRight: true,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, hipY - 8),
      rx: 60,
      ry: 11,
      label: 'Pelvis',
      labelRight: true,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 86, waistY + 14),
      p2: Offset(cx - 86, floorY),
      fieldIdx: 1,
      label: 'Iliac crest ht.',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 88, hipY + 6),
      p2: Offset(cx + 88, floorY),
      fieldIdx: 2,
      label: 'Prosthetic\nlen.',
      labelSide: 1,
    );
    _drawSideCaption(canvas, soundX, size.height - 12, 'Sound leg', false);
    _drawSideCaption(
      canvas,
      cx + s * 36,
      hipY + 34,
      'HD side (no thigh)',
      true,
    );
  }

  void _paintAkProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double hipY = size.height * 0.24;
    final double kneeY = size.height * 0.54;
    final double floorY = size.height * 0.86;
    final double s = isLeftAffected ? -1 : 1;
    final double soundX = cx - s * 28;
    final double affX = cx + s * 28;

    _drawPelvicRing(canvas, Offset(cx, hipY - 18), 80, 46);
    _drawStandingLeg(
      canvas,
      x: soundX,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 20,
      isLeft: !isLeftAffected,
      showFoot: true,
    );
    _drawStandingLeg(
      canvas,
      x: affX,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 20,
      isLeft: isLeftAffected,
      truncateY: hipY + (kneeY - hipY) * 0.78,
    );

    _drawCircLoop(canvas, center: Offset(affX, hipY + 14), rx: 22, ry: 6);
    _drawCircLoop(canvas, center: Offset(affX, hipY + 38), rx: 20, ry: 5.5);
    _drawCircLoop(canvas, center: Offset(affX, hipY + 62), rx: 18, ry: 5);

    _drawDimArrow(
      canvas,
      p1: Offset(cx - s * 78, hipY),
      p2: Offset(cx - s * 78, floorY),
      fieldIdx: 0,
      label: 'Sound leg',
      labelSide: s < 0 ? 1 : -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + s * 78, hipY),
      p2: Offset(cx + s * 78, hipY + (kneeY - hipY) * 0.80),
      fieldIdx: 2,
      label: 'Ischial to\ndistal',
      labelSide: s < 0 ? -1 : 1,
    );
    _drawSideCaption(canvas, soundX, size.height - 12, 'Sound', false);
    _drawSideCaption(canvas, affX, size.height - 12, 'AK stump', true);
  }

  void _paintKdProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double hipY = size.height * 0.24;
    final double kneeY = size.height * 0.54;
    final double floorY = size.height * 0.86;
    final double s = isLeftAffected ? -1 : 1;
    final double soundX = cx - s * 28;
    final double affX = cx + s * 28;

    _drawPelvicRing(canvas, Offset(cx, hipY - 18), 80, 46);
    _drawStandingLeg(
      canvas,
      x: soundX,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 20,
      isLeft: !isLeftAffected,
    );
    _drawStandingLeg(
      canvas,
      x: affX,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 20,
      isLeft: isLeftAffected,
      truncateY: kneeY + 2,
      bulbousEnd: true,
    );

    _drawCircLoop(canvas, center: Offset(affX, hipY + 26), rx: 21, ry: 5.5);
    _drawCircLoop(canvas, center: Offset(affX, kneeY - 18), rx: 17, ry: 5);
    _drawCaliper(
      canvas,
      p1: Offset(affX - 18, kneeY + 14),
      p2: Offset(affX + 18, kneeY + 14),
      fieldIdx: 2,
      label: 'Condyle ML',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + s * 78, hipY),
      p2: Offset(cx + s * 78, kneeY + 10),
      fieldIdx: 2,
      label: 'Ischial to\ncondyles',
      labelSide: s < 0 ? -1 : 1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - s * 78, hipY),
      p2: Offset(cx - s * 78, floorY),
      fieldIdx: 0,
      label: 'Sound leg',
      labelSide: s < 0 ? 1 : -1,
    );
    _drawSideCaption(canvas, soundX, size.height - 12, 'Sound', false);
    _drawSideCaption(canvas, affX, size.height - 12, 'KD stump', true);
  }

  void _paintBkProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double hipY = size.height * 0.20;
    final double kneeY = size.height * 0.50;
    final double floorY = size.height * 0.86;
    final double s = isLeftAffected ? -1 : 1;
    final double soundX = cx - s * 28;
    final double affX = cx + s * 28;
    final double stumpEndY = kneeY + (floorY - kneeY) * 0.50;

    _drawPelvicRing(canvas, Offset(cx, hipY - 16), 76, 40);
    _drawStandingLeg(
      canvas,
      x: soundX,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 19,
      isLeft: !isLeftAffected,
    );
    _drawStandingLeg(
      canvas,
      x: affX,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 19,
      isLeft: isLeftAffected,
      truncateY: stumpEndY,
    );

    _drawCircLoop(canvas, center: Offset(affX, kneeY + 14), rx: 16, ry: 4.8);
    _drawCircLoop(
      canvas,
      center: Offset(affX, stumpEndY - 16),
      rx: 13.5,
      ry: 4.5,
    );

    _drawDimArrow(
      canvas,
      p1: Offset(cx - s * 78, hipY),
      p2: Offset(cx - s * 78, floorY),
      fieldIdx: 0,
      label: 'Sound leg',
      labelSide: s < 0 ? 1 : -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - s * 56, kneeY),
      p2: Offset(cx - s * 56, floorY),
      fieldIdx: 1,
      label: 'MPT ht.',
      labelSide: s < 0 ? 1 : -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + s * 74, kneeY),
      p2: Offset(cx + s * 74, stumpEndY + 4),
      fieldIdx: 2,
      label: 'MPT to\ndistal',
      labelSide: s < 0 ? -1 : 1,
    );
    _drawSideCaption(canvas, soundX, size.height - 12, 'Sound', false);
    _drawSideCaption(canvas, affX, size.height - 12, 'BK stump', true);
  }

  void _paintSymesProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double hipY = size.height * 0.20;
    final double kneeY = size.height * 0.50;
    final double floorY = size.height * 0.86;
    final double s = isLeftAffected ? -1 : 1;
    final double soundX = cx - s * 28;
    final double affX = cx + s * 28;

    _drawStandingLeg(
      canvas,
      x: soundX,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 19,
      isLeft: !isLeftAffected,
    );
    _drawStandingLeg(
      canvas,
      x: affX,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 19,
      isLeft: isLeftAffected,
      truncateY: floorY - 22,
      bulbousEnd: true,
    );

    _drawCircLoop(canvas, center: Offset(affX, kneeY + 22), rx: 16, ry: 4.8);
    _drawCircLoop(canvas, center: Offset(affX, floorY - 40), rx: 11, ry: 4.2);
    _drawCaliper(
      canvas,
      p1: Offset(affX - 15, floorY - 10),
      p2: Offset(affX + 15, floorY - 10),
      fieldIdx: 2,
      label: 'Mall. ML',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + s * 74, kneeY),
      p2: Offset(cx + s * 74, floorY - 14),
      fieldIdx: 2,
      label: 'MPT to\ndistal',
      labelSide: s < 0 ? -1 : 1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - s * 78, hipY),
      p2: Offset(cx - s * 78, floorY),
      fieldIdx: 0,
      label: 'Sound leg',
      labelSide: s < 0 ? 1 : -1,
    );
    _drawSideCaption(canvas, soundX, size.height - 12, 'Sound', false);
    _drawSideCaption(canvas, affX, size.height - 12, "Syme's", true);
  }

  void _paintPartialFootProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    _drawPlantarFoot(
      canvas,
      center: Offset(cx - 56, size.height * 0.50),
      length: 120,
      width: 56,
      isRight: !isLeftAffected,
      amputateForefoot: true,
    );
    _drawPlantarFoot(
      canvas,
      center: Offset(cx + 56, size.height * 0.50),
      length: 120,
      width: 56,
      isRight: !isLeftAffected,
      amputateForefoot: false,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 104, size.height * 0.34),
      p2: Offset(cx - 104, size.height * 0.72),
      fieldIdx: 2,
      label: 'Stump len.',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 104, size.height * 0.24),
      p2: Offset(cx + 104, size.height * 0.72),
      fieldIdx: 0,
      label: 'Sound foot',
      labelSide: 1,
    );
    _drawSideCaption(canvas, cx - 56, size.height - 14, 'Residual foot', true);
    _drawSideCaption(canvas, cx + 56, size.height - 14, 'Sound foot', false);
  }

  // ===========================================================================
  // 2. UPPER LIMB PROSTHETICS (7) — STRICT LEVEL-ACCURATE ANATOMY!
  // ===========================================================================

  void _paintShoulderDisarticulation(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final bool affLeft = isLeftAffected;
    _drawTorsoBase(
      canvas,
      cx: cx,
      headTopY: size.height * 0.06,
      shoulderY: size.height * 0.26,
      waistY: size.height * 0.62,
      hipY: size.height * 0.76,
      halfShoulder: 46,
      showHead: true,
      drawLeftArm: !affLeft, // Affected side completely absent!
      drawRightArm: affLeft,
      armLength: 132,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.38),
      rx: 46,
      ry: 10,
      label: 'Chest',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 46, size.height * 0.29),
      p2: Offset(cx + 46, size.height * 0.29),
      fieldIdx: 3,
      label: 'Shoulder width',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + (affLeft ? 88 : -88), size.height * 0.26),
      p2: Offset(cx + (affLeft ? 88 : -88), size.height * 0.79),
      fieldIdx: 0,
      label: 'Sound arm',
      labelSide: affLeft ? 1 : -1,
    );
    _drawSideCaption(
      canvas,
      cx + (affLeft ? -48 : 48),
      size.height - 12,
      'SD side (no arm)',
      true,
    );
  }

  void _paintAeProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final bool affLeft = isLeftAffected;
    final double s = affLeft ? -1 : 1;
    // Affected arm has ONLY upper arm (humerus stump — NO elbow, NO forearm!)
    _drawTorsoBase(
      canvas,
      cx: cx,
      headTopY: size.height * 0.06,
      shoulderY: size.height * 0.26,
      waistY: size.height * 0.62,
      hipY: size.height * 0.76,
      halfShoulder: 46,
      showHead: true,
      drawLeftArm: true,
      drawRightArm: true,
      drawLeftForearm: !affLeft,
      drawRightForearm: affLeft,
      armLength: 132,
    );
    // Single humerus cue inside the affected stump
    final double sx = cx + s * 50;
    canvas.drawLine(
      Offset(sx, size.height * 0.30),
      Offset(sx + s * 5, size.height * 0.45),
      Paint()
        ..color = _boneStroke
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round,
    );
    _drawCircLoop(
      canvas,
      center: Offset(sx + s * 2, size.height * 0.34),
      rx: 14,
      ry: 4.5,
    );
    _drawCircLoop(
      canvas,
      center: Offset(sx + s * 5, size.height * 0.42),
      rx: 12,
      ry: 4,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + s * 86, size.height * 0.26),
      p2: Offset(cx + s * 86, size.height * 0.50),
      fieldIdx: 2,
      label: 'Axilla to\ndistal (AE)',
      labelSide: s,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - s * 86, size.height * 0.26),
      p2: Offset(cx - s * 86, size.height * 0.79),
      fieldIdx: 0,
      label: 'Sound arm',
      labelSide: -s,
    );
    _drawSideCaption(
      canvas,
      cx + s * 56,
      size.height - 12,
      'AE (humerus only)',
      true,
    );
    _drawSideCaption(canvas, cx - s * 56, size.height - 12, 'Sound', false);
  }

  void _paintEdProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final bool affLeft = isLeftAffected;
    final double s = affLeft ? -1 : 1;
    _drawTorsoBase(
      canvas,
      cx: cx,
      headTopY: size.height * 0.06,
      shoulderY: size.height * 0.26,
      waistY: size.height * 0.62,
      hipY: size.height * 0.76,
      halfShoulder: 46,
      showHead: true,
      drawLeftArm: true,
      drawRightArm: true,
      drawLeftForearm: !affLeft,
      drawRightForearm: affLeft,
      armLength: 132,
    );
    final double sx = cx + s * 50;
    canvas.drawLine(
      Offset(sx, size.height * 0.30),
      Offset(sx + s * 7, size.height * 0.48),
      Paint()
        ..color = _boneStroke
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round,
    );
    _drawCaliper(
      canvas,
      p1: Offset(sx + s * 7 - 11, size.height * 0.50),
      p2: Offset(sx + s * 7 + 11, size.height * 0.50),
      fieldIdx: 2,
      label: 'Epic. ML',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + s * 88, size.height * 0.26),
      p2: Offset(cx + s * 88, size.height * 0.51),
      fieldIdx: 2,
      label: 'Acromion\nto distal',
      labelSide: s,
    );
    _drawSideCaption(canvas, cx + s * 56, size.height - 12, 'ED stump', true);
    _drawSideCaption(canvas, cx - s * 56, size.height - 12, 'Sound', false);
  }

  void _paintBeProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final bool affLeft = isLeftAffected;
    final double s = affLeft ? -1 : 1;
    _drawTorsoBase(
      canvas,
      cx: cx,
      headTopY: size.height * 0.06,
      shoulderY: size.height * 0.26,
      waistY: size.height * 0.62,
      hipY: size.height * 0.76,
      halfShoulder: 46,
      showHead: true,
      drawLeftArm: true,
      drawRightArm: true,
      drawLeftHand: !affLeft,
      drawRightHand: affLeft,
      armLength: 120,
    );
    final double fx = cx + s * 60;
    _drawCircLoop(
      canvas,
      center: Offset(fx, size.height * 0.52),
      rx: 11,
      ry: 4,
    );
    _drawCircLoop(
      canvas,
      center: Offset(fx + s * 3, size.height * 0.62),
      rx: 9.5,
      ry: 3.5,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + s * 92, size.height * 0.46),
      p2: Offset(cx + s * 92, size.height * 0.67),
      fieldIdx: 2,
      label: 'Epicondyle\nto distal',
      labelSide: s,
    );
    _drawSideCaption(canvas, cx + s * 56, size.height - 12, 'BE stump', true);
    _drawSideCaption(canvas, cx - s * 56, size.height - 12, 'Sound', false);
  }

  void _paintWdProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final bool affLeft = isLeftAffected;
    final double s = affLeft ? -1 : 1;
    _drawTorsoBase(
      canvas,
      cx: cx,
      headTopY: size.height * 0.06,
      shoulderY: size.height * 0.26,
      waistY: size.height * 0.62,
      hipY: size.height * 0.76,
      halfShoulder: 46,
      showHead: true,
      drawLeftArm: true,
      drawRightArm: true,
      drawLeftHand: !affLeft,
      drawRightHand: affLeft,
      armLength: 132,
    );
    _drawCaliper(
      canvas,
      p1: Offset(cx + s * 64 - 10, size.height * 0.72),
      p2: Offset(cx + s * 64 + 10, size.height * 0.72),
      fieldIdx: 2,
      label: 'Styloid ML',
    );
    _drawSideCaption(canvas, cx + s * 58, size.height - 12, 'WD stump', true);
    _drawSideCaption(canvas, cx - s * 58, size.height - 12, 'Sound', false);
  }

  void _paintPartialHandProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    _drawHand(
      canvas,
      wristCenter: Offset(cx - 56, size.height * 0.64),
      scale: 1.05,
      isRight: !isLeftAffected,
      partialHandOnly: true,
    );
    _drawHand(
      canvas,
      wristCenter: Offset(cx + 56, size.height * 0.64),
      scale: 1.05,
      isRight: isLeftAffected,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx - 56, size.height * 0.56),
      rx: 22,
      ry: 6,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 98, size.height * 0.44),
      p2: Offset(cx - 98, size.height * 0.66),
      fieldIdx: 2,
      label: 'Stump len.',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 102, size.height * 0.28),
      p2: Offset(cx + 102, size.height * 0.66),
      fieldIdx: 0,
      label: 'Sound hand',
      labelSide: 1,
    );
    _drawSideCaption(canvas, cx - 56, size.height - 14, 'Partial hand', true);
    _drawSideCaption(canvas, cx + 56, size.height - 14, 'Sound hand', false);
  }

  void _paintFingerThumbProsthetic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    _drawHand(
      canvas,
      wristCenter: Offset(cx, size.height * 0.68),
      scale: 1.32,
      isRight: !isLeftAffected,
      amputateMiddleFinger: true,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 64, size.height * 0.28),
      p2: Offset(cx - 64, size.height * 0.42),
      fieldIdx: 2,
      label: 'Stump len.',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 68, size.height * 0.22),
      p2: Offset(cx + 68, size.height * 0.44),
      fieldIdx: 0,
      label: 'Sound digit',
      labelSide: 1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 14,
      'Finger / digit amputation',
      true,
    );
  }

  // ===========================================================================
  // 3. LOWER LIMB ORTHOTICS (8) — INTACT FEET ALWAYS PRESENT!
  // ===========================================================================

  void _paintHkafo(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double waistY = size.height * 0.16;
    final double hipY = size.height * 0.28;
    final double kneeY = size.height * 0.56;
    final double floorY = size.height * 0.86;
    _drawPelvicRing(canvas, Offset(cx, hipY - 14), 84, 48);
    _drawStandingLeg(
      canvas,
      x: cx - 28,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 20,
      isLeft: true,
    );
    _drawStandingLeg(
      canvas,
      x: cx + 28,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 20,
      isLeft: false,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, waistY + 12),
      rx: 52,
      ry: 9,
      label: 'Pelvic',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx + 28, hipY + 34),
      rx: 19,
      ry: 5,
      label: 'Thigh',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx + 28, kneeY + 34),
      rx: 15,
      ry: 4.5,
      label: 'Calf',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 78, waistY + 14),
      p2: Offset(cx - 78, floorY),
      fieldIdx: 0,
      label: 'Troch. ht.',
      labelSide: -1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'HKAFO (bilateral intact feet)',
      true,
    );
  }

  void _paintKafo(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double hipY = size.height * 0.16;
    final double kneeY = size.height * 0.50;
    final double floorY = size.height * 0.86;
    _drawStandingLeg(
      canvas,
      x: cx,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 26,
      isLeft: isLeftAffected,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, hipY + 36),
      rx: 24,
      ry: 6,
      label: 'Thigh',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, kneeY + 42),
      rx: 18,
      ry: 5,
      label: 'Max calf',
    );
    _drawCaliper(
      canvas,
      p1: Offset(cx - 22, kneeY),
      p2: Offset(cx + 22, kneeY),
      fieldIdx: 2,
      label: 'Knee ML',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 66, hipY + 6),
      p2: Offset(cx - 66, floorY),
      fieldIdx: 0,
      label: 'Prox. thigh\nht.',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 42, kneeY),
      p2: Offset(cx - 42, floorY),
      fieldIdx: 1,
      label: 'Knee ht.',
      labelSide: -1,
    );
    _drawSideCaption(canvas, cx, size.height - 12, 'KAFO (intact foot)', true);
  }

  void _paintCaliper(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double hipY = size.height * 0.18;
    final double kneeY = size.height * 0.50;
    final double floorY = size.height * 0.86;
    _drawStandingLeg(
      canvas,
      x: cx,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 24,
      isLeft: false,
    );
    // Lateral upright bar cue
    canvas.drawLine(
      Offset(cx - 22, hipY + 12),
      Offset(cx - 14, floorY - 6),
      Paint()
        ..color = _accent
        ..strokeWidth = 2.0,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 66, hipY + 8),
      p2: Offset(cx - 66, floorY),
      fieldIdx: 0,
      label: 'Ischial ht.',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 58, kneeY),
      p2: Offset(cx + 58, floorY),
      fieldIdx: 1,
      label: 'Knee center',
      labelSide: 1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'Ischial-bearing caliper',
      true,
    );
  }

  void _paintKo(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double hipY = size.height * 0.14;
    final double kneeY = size.height * 0.50;
    final double floorY = size.height * 0.86;
    _drawStandingLeg(
      canvas,
      x: cx,
      hipY: hipY,
      kneeY: kneeY,
      ankleY: floorY - 12,
      floorY: floorY,
      thighHalfW: 25,
      isLeft: isLeftAffected,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, kneeY - 38),
      rx: 22,
      ry: 5.5,
      label: 'Thigh',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, kneeY),
      rx: 20,
      ry: 5.5,
      label: 'Patella',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, kneeY + 38),
      rx: 18,
      ry: 5,
      label: 'Calf',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 66, kneeY - 48),
      p2: Offset(cx - 66, kneeY),
      fieldIdx: 0,
      label: 'Prox. span',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 66, kneeY),
      p2: Offset(cx - 66, kneeY + 48),
      fieldIdx: 1,
      label: 'Dist. span',
      labelSide: -1,
    );
    _drawSideCaption(canvas, cx, size.height - 12, 'KO (intact limb)', true);
  }

  void _paintAfo(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double topY = size.height * 0.18;
    final double floorY = size.height * 0.80;
    // Lateral lower leg + intact plantigrade foot facing right
    final Path leg =
        Path()
          ..moveTo(cx - 34, topY)
          ..quadraticBezierTo(cx - 42, topY + 56, cx - 28, floorY - 16)
          ..quadraticBezierTo(cx - 32, floorY, cx - 10, floorY)
          ..lineTo(cx + 58, floorY)
          ..quadraticBezierTo(cx + 68, floorY - 10, cx + 46, floorY - 22)
          ..lineTo(cx + 2, floorY - 38)
          ..quadraticBezierTo(cx + 10, topY + 48, cx + 6, topY);
    _fillAndStroke(canvas, leg);
    _drawCircLoop(
      canvas,
      center: Offset(cx - 14, topY + 40),
      rx: 22,
      ry: 6,
      label: 'Max calf',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx - 13, floorY - 36),
      rx: 15,
      ry: 4.5,
      label: 'Ankle',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 68, topY + 12),
      p2: Offset(cx - 68, floorY),
      fieldIdx: 0,
      label: 'Fib. head\nht.',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 30, floorY + 16),
      p2: Offset(cx + 62, floorY + 16),
      fieldIdx: 3,
      label: 'Foot length',
      labelSide: 1,
    );
    _drawSideCaption(canvas, cx, size.height - 12, 'AFO (intact foot)', true);
  }

  void _paintSmo(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double topY = size.height * 0.24;
    final double floorY = size.height * 0.78;
    final Path foot =
        Path()
          ..moveTo(cx - 36, topY)
          ..lineTo(cx - 32, floorY - 18)
          ..quadraticBezierTo(cx - 34, floorY, cx - 8, floorY)
          ..lineTo(cx + 66, floorY)
          ..quadraticBezierTo(cx + 76, floorY - 12, cx + 46, floorY - 28)
          ..lineTo(cx + 4, floorY - 46)
          ..lineTo(cx + 6, topY);
    _fillAndStroke(canvas, foot);
    _drawCircLoop(
      canvas,
      center: Offset(cx - 15, topY + 26),
      rx: 22,
      ry: 6,
      label: 'Supramall.',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx + 26, floorY - 18),
      rx: 12,
      ry: 18,
      label: 'Midfoot',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 34, floorY + 18),
      p2: Offset(cx + 70, floorY + 18),
      fieldIdx: 0,
      label: 'Foot length',
      labelSide: 1,
    );
    _drawSideCaption(canvas, cx, size.height - 12, 'SMO (intact foot)', true);
  }

  void _paintFoInsole(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    _drawPlantarFoot(
      canvas,
      center: Offset(cx, size.height * 0.50),
      length: 136,
      width: 62,
      isRight: !isLeftAffected,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 64, size.height * 0.20),
      p2: Offset(cx - 64, size.height * 0.78),
      fieldIdx: 0,
      label: 'Total foot\nlen.',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 64, size.height * 0.34),
      p2: Offset(cx + 64, size.height * 0.72),
      fieldIdx: 3,
      label: 'Arch len.',
      labelSide: 1,
    );
    _drawCaliper(
      canvas,
      p1: Offset(cx - 30, size.height * 0.36),
      p2: Offset(cx + 30, size.height * 0.36),
      label: 'Forefoot',
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'Plantar footprint (FO / UCBL)',
      true,
    );
  }

  void _paintCtevBootsBar(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    _drawPlantarFoot(
      canvas,
      center: Offset(cx - 56, size.height * 0.48),
      length: 100,
      width: 46,
      isRight: false,
    );
    _drawPlantarFoot(
      canvas,
      center: Offset(cx + 56, size.height * 0.48),
      length: 100,
      width: 46,
      isRight: true,
    );
    // Denis Browne abduction bar
    final RRect bar = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, size.height * 0.68),
        width: 148,
        height: 11,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(bar, _fillPaint);
    canvas.drawRRect(bar, _linePaint);
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 72, size.height * 0.79),
      p2: Offset(cx + 72, size.height * 0.79),
      fieldIdx: 2,
      label: 'Shoulder width (bar)',
      labelSide: 1,
    );
    _drawSideCaption(canvas, cx, size.height - 12, 'CTEV Boots & Bar', true);
  }

  // ===========================================================================
  // 4. UPPER LIMB ORTHOTICS (5) — INTACT HANDS ALWAYS PRESENT!
  // ===========================================================================

  void _paintSoSewho(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    _drawTorsoBase(
      canvas,
      cx: cx,
      headTopY: size.height * 0.06,
      shoulderY: size.height * 0.26,
      waistY: size.height * 0.62,
      hipY: size.height * 0.76,
      halfShoulder: 46,
      showHead: true,
      drawLeftArm: true,
      drawRightArm: true,
      armLength: 130,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.36),
      rx: 46,
      ry: 9,
      label: 'Chest',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 46, size.height * 0.28),
      p2: Offset(cx + 46, size.height * 0.28),
      label: 'Shoulder width',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 88, size.height * 0.26),
      p2: Offset(cx + 88, size.height * 0.79),
      fieldIdx: 0,
      label: 'Total arm',
      labelSide: 1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'SO / SEWHO (intact arms & hands)',
      true,
    );
  }

  void _paintHumeralOrthotic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final Path arm =
        Path()
          ..moveTo(cx - 28, size.height * 0.14)
          ..quadraticBezierTo(
            cx - 34,
            size.height * 0.44,
            cx - 22,
            size.height * 0.76,
          )
          ..lineTo(cx + 22, size.height * 0.76)
          ..quadraticBezierTo(
            cx + 34,
            size.height * 0.44,
            cx + 28,
            size.height * 0.14,
          );
    _fillAndStroke(canvas, arm);
    // Single humerus bone line
    canvas.drawLine(
      Offset(cx, size.height * 0.18),
      Offset(cx, size.height * 0.72),
      Paint()
        ..color = _boneStroke
        ..strokeWidth = 6.0
        ..strokeCap = StrokeCap.round,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.28),
      rx: 28,
      ry: 6,
      label: 'Prox. arm',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.46),
      rx: 26,
      ry: 6,
      label: 'Mid-humeral',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.64),
      rx: 23,
      ry: 5.5,
      label: 'Distal arm',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 66, size.height * 0.18),
      p2: Offset(cx - 66, size.height * 0.72),
      fieldIdx: 0,
      label: 'Acromion\nto elbow',
      labelSide: -1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'Humeral cuff (HO / Sarmiento)',
      true,
    );
  }

  void _paintEoEwho(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final Path arm =
        Path()
          ..moveTo(cx - 24, size.height * 0.14)
          ..lineTo(cx - 20, size.height * 0.44)
          ..lineTo(cx - 14, size.height * 0.72)
          ..lineTo(cx + 14, size.height * 0.72)
          ..lineTo(cx + 20, size.height * 0.44)
          ..lineTo(cx + 24, size.height * 0.14);
    _fillAndStroke(canvas, arm);
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.26),
      rx: 22,
      ry: 5.5,
      label: 'Prox. arm',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.44),
      rx: 20,
      ry: 5.5,
      label: 'Elbow',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.62),
      rx: 16,
      ry: 4.5,
      label: 'Forearm',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 62, size.height * 0.16),
      p2: Offset(cx - 62, size.height * 0.44),
      fieldIdx: 0,
      label: 'Axilla to\nelbow',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 62, size.height * 0.44),
      p2: Offset(cx - 62, size.height * 0.72),
      fieldIdx: 1,
      label: 'Elbow to\nwrist',
      labelSide: -1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'EO / EWHO (intact elbow)',
      true,
    );
  }

  void _paintWhoWo(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final Path forearm =
        Path()
          ..moveTo(cx - 24, size.height * 0.62)
          ..lineTo(cx - 16, size.height * 0.86)
          ..lineTo(cx + 16, size.height * 0.86)
          ..lineTo(cx + 24, size.height * 0.62);
    _fillAndStroke(canvas, forearm);
    _drawHand(
      canvas,
      wristCenter: Offset(cx, size.height * 0.56),
      scale: 1.0,
      isRight: !isLeftAffected,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.78),
      rx: 19,
      ry: 5,
      label: 'Forearm',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.60),
      rx: 18,
      ry: 4.8,
      label: 'Wrist',
    );
    _drawCaliper(
      canvas,
      p1: Offset(cx - 22, size.height * 0.44),
      p2: Offset(cx + 22, size.height * 0.44),
      label: 'MCP width',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 66, size.height * 0.58),
      p2: Offset(cx - 66, size.height * 0.86),
      fieldIdx: 0,
      label: 'Forearm\nlen.',
      labelSide: -1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'WHO / WO (intact hand)',
      true,
    );
  }

  void _paintHandFingerOrthotic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    _drawHand(
      canvas,
      wristCenter: Offset(cx, size.height * 0.66),
      scale: 1.32,
      isRight: !isLeftAffected,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.56),
      rx: 28,
      ry: 6.5,
      label: 'Palm',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 72, size.height * 0.24),
      p2: Offset(cx - 72, size.height * 0.68),
      fieldIdx: 0,
      label: 'Hand len.',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 72, size.height * 0.24),
      p2: Offset(cx + 72, size.height * 0.48),
      fieldIdx: 1,
      label: 'Finger len.',
      labelSide: 1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'Hand / Finger / Thumb Spica',
      true,
    );
  }

  // ===========================================================================
  // 5. SPINAL ORTHOTICS (5)
  // ===========================================================================

  void _paintCervicalOrthotic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    _drawTorsoBase(
      canvas,
      cx: cx,
      headTopY: size.height * 0.14,
      shoulderY: size.height * 0.56,
      waistY: size.height * 0.80,
      hipY: size.height * 0.86,
      halfShoulder: 54,
      showHead: true,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.42),
      rx: 16,
      ry: 4.5,
      label: 'Neck',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.50),
      rx: 22,
      ry: 5.5,
      label: 'Neck base',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 46, size.height * 0.34),
      p2: Offset(cx - 46, size.height * 0.56),
      fieldIdx: 0,
      label: 'Chin to\nsternal',
      labelSide: -1,
    );
    _drawCaliper(
      canvas,
      p1: Offset(cx - 20, size.height * 0.32),
      p2: Offset(cx + 20, size.height * 0.32),
      label: 'Jaw width',
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'CO (Cervical collar)',
      true,
    );
  }

  void _paintCtoOrthotic(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    _drawTorsoBase(
      canvas,
      cx: cx,
      headTopY: size.height * 0.10,
      shoulderY: size.height * 0.42,
      waistY: size.height * 0.78,
      hipY: size.height * 0.86,
      halfShoulder: 52,
      showHead: true,
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.34),
      rx: 16,
      ry: 4.5,
      label: 'Neck',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.58),
      rx: 46,
      ry: 10,
      label: 'Chest',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 72, size.height * 0.28),
      p2: Offset(cx - 72, size.height * 0.44),
      fieldIdx: 0,
      label: 'Chin to\nsternal',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 72, size.height * 0.24),
      p2: Offset(cx + 72, size.height * 0.62),
      fieldIdx: 2,
      label: 'Occiput\nto T4',
      labelSide: 1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'CTO (Cervicothoracic)',
      true,
    );
  }

  void _paintTlsoScoliosis(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double topY = size.height * 0.16;
    final double waistY = size.height * 0.52;
    final double hipY = size.height * 0.70;
    _drawTorsoBase(
      canvas,
      cx: cx,
      headTopY: size.height * 0.02,
      shoulderY: topY,
      waistY: waistY,
      hipY: hipY,
      halfShoulder: 50,
    );
    _drawPelvicRing(canvas, Offset(cx, hipY - 8), 76, 42);

    // Live coronal scoliosis spine curve from Cobb angle
    final double cobb = (primaryCobbDeg ?? 0).clamp(0.0, 60.0);
    final double curveAmp = cobb == 0 ? 4.0 : 5.0 + (cobb / 60.0) * 18.0;
    final Path spine =
        Path()
          ..moveTo(cx, topY + 6)
          ..cubicTo(
            cx + curveAmp,
            size.height * 0.32,
            cx - curveAmp * 0.55,
            size.height * 0.54,
            cx,
            hipY - 6,
          );
    canvas.drawPath(
      spine,
      Paint()
        ..color = _accent
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    _drawCircLoop(
      canvas,
      center: Offset(cx, topY + 26),
      rx: 46,
      ry: 8.5,
      label: 'Axilla',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, waistY - 12),
      rx: 42,
      ry: 8,
      label: 'Xiphoid',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, waistY + 12),
      rx: 38,
      ry: 7.5,
      label: 'Waist',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, hipY),
      rx: 44,
      ry: 8.5,
      label: 'Pelvis',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 78, topY + 12),
      p2: Offset(cx - 78, hipY + 14),
      fieldIdx: 0,
      label: 'Sternal to\npubis',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 78, topY + 4),
      p2: Offset(cx + 78, hipY + 14),
      fieldIdx: 2,
      label: 'C7 to\nsacrum',
      labelSide: 1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      cobb > 0
          ? 'TLSO / Scoliosis • Cobb ${cobb.toStringAsFixed(0)}°'
          : 'TLSO / Scoliosis brace',
      true,
    );
  }

  void _paintLsoSio(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double ribY = size.height * 0.24;
    final double waistY = size.height * 0.44;
    final double hipY = size.height * 0.66;
    final Path torso =
        Path()
          ..moveTo(cx - 50, ribY - 18)
          ..lineTo(cx - 42, waistY)
          ..quadraticBezierTo(cx - 56, hipY, cx - 50, hipY + 28)
          ..lineTo(cx + 50, hipY + 28)
          ..quadraticBezierTo(cx + 56, hipY, cx + 42, waistY)
          ..lineTo(cx + 50, ribY - 18);
    _fillAndStroke(canvas, torso);
    _drawPelvicRing(canvas, Offset(cx, hipY - 4), 86, 54);
    _drawCircLoop(
      canvas,
      center: Offset(cx, ribY),
      rx: 48,
      ry: 8.5,
      label: 'Lower rib',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, waistY),
      rx: 42,
      ry: 8,
      label: 'Waist',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, hipY + 2),
      rx: 52,
      ry: 9,
      label: 'Trochanter',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 80, ribY),
      p2: Offset(cx - 80, hipY + 22),
      fieldIdx: 0,
      label: 'Xiphoid\nto pubis',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 82, waistY),
      p2: Offset(cx + 82, hipY + 22),
      fieldIdx: 2,
      label: 'Post. waist\nto sacrum',
      labelSide: 1,
    );
    _drawSideCaption(
      canvas,
      cx,
      size.height - 12,
      'LSO / SIO (lumbar & pelvic ring)',
      true,
    );
  }

  void _paintHaloVest(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    _drawTorsoBase(
      canvas,
      cx: cx,
      headTopY: size.height * 0.14,
      shoulderY: size.height * 0.44,
      waistY: size.height * 0.78,
      hipY: size.height * 0.86,
      halfShoulder: 50,
      showHead: true,
    );
    // Cranial pin halo ring
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, size.height * 0.21),
        width: 46,
        height: 11,
      ),
      Paint()
        ..color = _accent
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke,
    );
    // 4 upright metal supports
    for (final double s in const <double>[-1, 1]) {
      canvas.drawLine(
        Offset(cx + s * 22, size.height * 0.22),
        Offset(cx + s * 32, size.height * 0.48),
        Paint()
          ..color = _ink
          ..strokeWidth = 2.2,
      );
    }
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.56),
      rx: 44,
      ry: 9,
      label: 'Chest',
    );
    _drawCircLoop(
      canvas,
      center: Offset(cx, size.height * 0.72),
      rx: 38,
      ry: 8,
      label: 'Waist',
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx - 72, size.height * 0.21),
      p2: Offset(cx - 72, size.height * 0.44),
      fieldIdx: 0,
      label: 'Pin to\nshoulder',
      labelSide: -1,
    );
    _drawDimArrow(
      canvas,
      p1: Offset(cx + 72, size.height * 0.21),
      p2: Offset(cx + 72, size.height * 0.74),
      fieldIdx: 2,
      label: 'Upright\nht.',
      labelSide: 1,
    );
    _drawSideCaption(canvas, cx, size.height - 12, 'Halo-Vest orthosis', true);
  }

  @override
  bool shouldRepaint(covariant ClinicalSheetDiagramPainter oldDelegate) {
    return oldDelegate.family != family ||
        oldDelegate.isLeftAffected != isLeftAffected ||
        oldDelegate.isDark != isDark ||
        oldDelegate.activeFieldIndex != activeFieldIndex ||
        oldDelegate.filledIndices != filledIndices ||
        oldDelegate.primaryCobbDeg != primaryCobbDeg;
  }
}

/// Compact clinical Measurement Key matching the 5 reference sheets.
class ClinicalMeasurementKeyBar extends StatelessWidget {
  const ClinicalMeasurementKeyBar({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color lineColor =
        theme.brightness == Brightness.dark
            ? AppColors.secondaryDark
            : const Color(0xFF1D4ED8);
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: <Widget>[
        _KeyItem(
          icon: Icons.autorenew_rounded,
          label: 'Circumference (Tape)',
          color: lineColor,
        ),
        _KeyItem(
          icon: Icons.swap_vert_rounded,
          label: 'Height / Length',
          color: lineColor,
        ),
        _KeyItem(
          icon: Icons.swap_horiz_rounded,
          label: 'M-L / A-P Width (Caliper)',
          color: lineColor,
        ),
      ],
    );
  }
}

class _KeyItem extends StatelessWidget {
  const _KeyItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

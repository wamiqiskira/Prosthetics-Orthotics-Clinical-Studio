import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../themes/app_colors.dart';

/// Shared procedural medical-illustration renderer for sculpted osteological
/// bones, articular cartilage, and natural soft-tissue envelopes.
///
/// 100% pure Dart/Canvas (CC0, zero external image assets), fast at 60/120 Hz,
/// and tuned for both warm-cream light mode and pine-slate dark mode.
class NaturalBoneRenderer {
  NaturalBoneRenderer._();

  /// Renders a natural osteological bone with soft ambient occlusion,
  /// multi-stop cylindrical ivory gradient, periosteal specular ridge, and
  /// crisp cortical hairline outline.
  static void drawNaturalBone(
    Canvas canvas,
    Path path, {
    required Rect bounds,
    required bool isDark,
    bool vertical = true,
    Path? highlightRidge,
    double opacity = 1.0,
    double strokeWidth = 1.15,
  }) {
    final double a = opacity.clamp(0.0, 1.0);
    if (a <= 0.01 || bounds.isEmpty) return;

    // 1. Soft ambient occlusion drop shadow for anatomical depth.
    canvas.save();
    canvas.translate(vertical ? 1.5 : 0.8, vertical ? 1.8 : 2.2);
    canvas.drawPath(
      path,
      Paint()
        ..color = (isDark ? Colors.black : const Color(0xFF3E352A)).withValues(
          alpha: (isDark ? 0.34 : 0.14) * a,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );
    canvas.restore();

    // 2. Multi-stop cylindrical osteological ivory gradient.
    final Alignment begin =
        vertical ? const Alignment(-0.85, -0.35) : const Alignment(-0.2, -0.95);
    final Alignment end =
        vertical ? const Alignment(0.9, 0.35) : const Alignment(0.2, 0.95);
    final List<Color> stops =
        isDark
            ? <Color>[
              const Color(0xFFF3ECE0).withValues(alpha: a),
              const Color(0xFFE3D8C3).withValues(alpha: a),
              const Color(0xFFC5B59B).withValues(alpha: a),
              const Color(0xFF93836B).withValues(alpha: a),
            ]
            : <Color>[
              const Color(0xFFFCF9F2).withValues(alpha: a),
              const Color(0xFFF0E8D7).withValues(alpha: a),
              const Color(0xFFD8C9B0).withValues(alpha: a),
              const Color(0xFFB5A286).withValues(alpha: a),
            ];

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: begin,
          end: end,
          colors: stops,
          stops: const <double>[0.0, 0.36, 0.72, 1.0],
        ).createShader(bounds),
    );

    // 3. Subtle periosteal specular sheen / anatomical crest highlight.
    if (highlightRidge != null) {
      canvas.save();
      canvas.clipPath(path);
      canvas.drawPath(
        highlightRidge,
        Paint()
          ..color = Colors.white.withValues(alpha: (isDark ? 0.38 : 0.56) * a)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
      canvas.restore();
    }

    // 4. Crisp cortical hairline contour.
    canvas.drawPath(
      path,
      Paint()
        ..color = (isDark ? const Color(0xFF7D6F5B) : const Color(0xFF786955))
            .withValues(alpha: 0.88 * a)
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  /// Subtle hyaline articular cartilage tint at joint interfaces.
  static void drawArticularCartilage(
    Canvas canvas,
    Offset center,
    double rx,
    double ry, {
    required bool isDark,
    double rotation = 0,
    double opacity = 1.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (rotation != 0) canvas.rotate(rotation);
    final Rect r = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 2,
      height: ry * 2,
    );
    canvas.drawOval(
      r,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            (isDark ? const Color(0xFFD5E6E1) : const Color(0xFFE3EFF0))
                .withValues(alpha: 0.72 * opacity),
            (isDark ? const Color(0xFF93B3AC) : const Color(0xFFBBD0D3))
                .withValues(alpha: 0.25 * opacity),
          ],
        ).createShader(r),
    );
    canvas.restore();
  }

  /// Soft directional translucent skin/muscle tissue volume envelope.
  static void drawSculptedTissue(
    Canvas canvas,
    Path path, {
    required Rect bounds,
    required bool isDark,
    bool vertical = false,
    bool isGhost = false,
  }) {
    if (bounds.isEmpty) return;
    final Alignment begin =
        vertical ? const Alignment(-0.9, -0.1) : const Alignment(0.0, -1.0);
    final Alignment end =
        vertical ? const Alignment(0.95, 0.15) : const Alignment(0.0, 1.0);
    final List<Color> colors =
        isGhost
            ? (isDark
                ? <Color>[
                  const Color(0xFF3C5168).withValues(alpha: 0.30),
                  const Color(0xFF243446).withValues(alpha: 0.20),
                  const Color(0xFF141F2B).withValues(alpha: 0.32),
                ]
                : <Color>[
                  const Color(0xFFE6EDF3).withValues(alpha: 0.62),
                  const Color(0xFFD7E2EC).withValues(alpha: 0.45),
                  const Color(0xFFC3D2DF).withValues(alpha: 0.56),
                ])
            : (isDark
                ? <Color>[
                  const Color(0xFF3C5168).withValues(alpha: 0.48),
                  const Color(0xFF243446).withValues(alpha: 0.36),
                  const Color(0xFF141F2B).withValues(alpha: 0.52),
                ]
                : <Color>[
                  const Color(0xFFF1F5F9).withValues(alpha: 0.90),
                  const Color(0xFFE2E8F0).withValues(alpha: 0.72),
                  const Color(0xFFCBD5E1).withValues(alpha: 0.80),
                ]);

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: begin,
          end: end,
          colors: colors,
          stops: const <double>[0.0, 0.46, 1.0],
        ).createShader(bounds),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = (isDark ? const Color(0xFF7B95B0) : const Color(0xFF64748B))
            .withValues(alpha: isGhost ? 0.32 : 0.46)
        ..strokeWidth = isGhost ? 1.0 : 1.25
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }
}

/// Detailed cubic-Bezier osteological path builders for clinical diagrams.
class AnatomicalBonePaths {
  AnatomicalBonePaths._();

  /// Renders a natural anterior pelvis with iliac wings, ASIS, sacrum,
  /// acetabula, pubic arch, ischial tuberosities, and hollow obturator foramina.
  static void drawNaturalPelvis(
    Canvas canvas, {
    required Offset center,
    required double width,
    required double height,
    required bool isDark,
    double opacity = 1.0,
  }) {
    final double hw = width / 2;
    final double hh = height / 2;
    final double cx = center.dx;
    final double cy = center.dy;

    final Path pelvis = Path()..fillType = PathFillType.evenOdd;
    // Outer iliac wing, ASIS, acetabular rim, ischial tuberosity, pubic arch.
    pelvis.moveTo(cx - hw * 0.24, cy - hh * 0.62);
    // Left iliac crest & flare
    pelvis.cubicTo(
      cx - hw * 0.56,
      cy - hh * 0.96,
      cx - hw * 1.02,
      cy - hh * 0.72,
      cx - hw * 0.96,
      cy - hh * 0.14,
    );
    // Left ASIS -> acetabular notch -> ischial tuberosity
    pelvis.cubicTo(
      cx - hw * 0.90,
      cy + hh * 0.14,
      cx - hw * 0.68,
      cy + hh * 0.28,
      cx - hw * 0.62,
      cy + hh * 0.58,
    );
    pelvis.cubicTo(
      cx - hw * 0.56,
      cy + hh * 0.92,
      cx - hw * 0.34,
      cy + hh * 0.98,
      cx - hw * 0.14,
      cy + hh * 0.72,
    );
    // Subpubic arch
    pelvis.quadraticBezierTo(
      cx,
      cy + hh * 0.56,
      cx + hw * 0.14,
      cy + hh * 0.72,
    );
    // Right ischial tuberosity -> acetabulum -> iliac flare
    pelvis.cubicTo(
      cx + hw * 0.34,
      cy + hh * 0.98,
      cx + hw * 0.56,
      cy + hh * 0.92,
      cx + hw * 0.62,
      cy + hh * 0.58,
    );
    pelvis.cubicTo(
      cx + hw * 0.68,
      cy + hh * 0.28,
      cx + hw * 0.90,
      cy + hh * 0.14,
      cx + hw * 0.96,
      cy - hh * 0.14,
    );
    pelvis.cubicTo(
      cx + hw * 1.02,
      cy - hh * 0.72,
      cx + hw * 0.56,
      cy - hh * 0.96,
      cx + hw * 0.24,
      cy - hh * 0.62,
    );
    pelvis.quadraticBezierTo(
      cx,
      cy - hh * 0.80,
      cx - hw * 0.24,
      cy - hh * 0.62,
    );
    pelvis.close();

    // Inner pelvic inlet cutout
    final Path inlet =
        Path()
          ..moveTo(cx, cy - hh * 0.32)
          ..cubicTo(
            cx + hw * 0.36,
            cy - hh * 0.30,
            cx + hw * 0.42,
            cy + hh * 0.08,
            cx + hw * 0.18,
            cy + hh * 0.34,
          )
          ..quadraticBezierTo(
            cx,
            cy + hh * 0.42,
            cx - hw * 0.18,
            cy + hh * 0.34,
          )
          ..cubicTo(
            cx - hw * 0.42,
            cy + hh * 0.08,
            cx - hw * 0.36,
            cy - hh * 0.30,
            cx,
            cy - hh * 0.32,
          )
          ..close();
    pelvis.addPath(inlet, Offset.zero);

    // Bilateral hollow obturator foramina
    pelvis.addOval(
      Rect.fromCenter(
        center: Offset(cx - hw * 0.34, cy + hh * 0.54),
        width: hw * 0.24,
        height: hh * 0.28,
      ),
    );
    pelvis.addOval(
      Rect.fromCenter(
        center: Offset(cx + hw * 0.34, cy + hh * 0.54),
        width: hw * 0.24,
        height: hh * 0.28,
      ),
    );

    final Rect bounds = pelvis.getBounds();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      pelvis,
      bounds: bounds,
      isDark: isDark,
      vertical: false,
      opacity: opacity,
      strokeWidth: 1.05,
    );

    // Sacrum subtle contour in the posterior center
    final Path sacrum =
        Path()
          ..moveTo(cx - hw * 0.20, cy - hh * 0.68)
          ..quadraticBezierTo(
            cx,
            cy - hh * 0.80,
            cx + hw * 0.20,
            cy - hh * 0.68,
          )
          ..lineTo(cx + hw * 0.12, cy - hh * 0.20)
          ..quadraticBezierTo(
            cx,
            cy - hh * 0.08,
            cx - hw * 0.12,
            cy - hh * 0.20,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      sacrum,
      bounds: sacrum.getBounds(),
      isDark: isDark,
      vertical: false,
      opacity: opacity * 0.92,
      strokeWidth: 0.9,
    );

    // Pubic symphysis line
    canvas.drawLine(
      Offset(cx, cy + hh * 0.42),
      Offset(cx, cy + hh * 0.62),
      Paint()
        ..color = (isDark ? const Color(0xFF7D6F5B) : const Color(0xFF786955))
            .withValues(alpha: 0.65 * opacity)
        ..strokeWidth = 1.2,
    );
  }

  /// Vertical standing femur with spherical head, angled neck, greater/lesser
  /// trochanters, organic bowed shaft, and bilobed distal condyles.
  static void drawVerticalFemur(
    Canvas canvas, {
    required double hipX,
    required double hipY,
    required double kneeX,
    required double kneeY,
    required double shaftWidth,
    required bool isLateralLeft,
    required bool isDark,
    bool truncated = false,
    double opacity = 1.0,
  }) {
    final double lat = isLateralLeft ? -1.0 : 1.0;
    final double len = kneeY - hipY;
    final double headR = shaftWidth * 0.95;
    final double trochX = hipX + lat * shaftWidth * 1.45;
    final double trochY = hipY + len * 0.05;
    final double midX = (trochX + kneeX) / 2 + lat * shaftWidth * 0.22;
    final double midY = hipY + len * 0.52;
    final double sw = shaftWidth * 0.50;

    final Path p = Path();
    if (truncated) {
      p
        ..moveTo(hipX - lat * headR * 0.72, hipY - headR * 0.55)
        ..cubicTo(
          hipX - lat * headR * 1.05,
          hipY + headR * 0.35,
          hipX - lat * headR * 0.15,
          hipY + headR * 0.95,
          hipX + lat * shaftWidth * 0.70,
          hipY + len * 0.18,
        )
        ..quadraticBezierTo(
          midX - lat * sw * 0.95,
          midY,
          kneeX - lat * sw * 0.90,
          kneeY - shaftWidth * 0.35,
        )
        ..quadraticBezierTo(
          kneeX,
          kneeY + shaftWidth * 0.45,
          kneeX + lat * sw * 0.92,
          kneeY - shaftWidth * 0.35,
        )
        ..quadraticBezierTo(
          midX + lat * sw * 0.95,
          midY,
          trochX + lat * sw * 0.85,
          trochY + shaftWidth * 0.30,
        )
        ..cubicTo(
          trochX + lat * sw * 0.75,
          hipY - headR * 0.45,
          hipX + lat * shaftWidth * 0.75,
          hipY - headR * 0.42,
          hipX + lat * shaftWidth * 0.35,
          hipY - headR * 0.65,
        )
        ..quadraticBezierTo(
          hipX - lat * headR * 0.25,
          hipY - headR * 1.08,
          hipX - lat * headR * 0.72,
          hipY - headR * 0.55,
        )
        ..close();
    } else {
      p
        ..moveTo(hipX - lat * headR * 0.72, hipY - headR * 0.55)
        ..cubicTo(
          hipX - lat * headR * 1.05,
          hipY + headR * 0.35,
          hipX - lat * headR * 0.15,
          hipY + headR * 0.95,
          hipX + lat * shaftWidth * 0.70,
          hipY + len * 0.18,
        )
        // Lesser trochanter -> medial shaft -> medial condyle
        ..quadraticBezierTo(
          midX - lat * sw * 0.92,
          midY,
          kneeX - lat * shaftWidth * 1.28,
          kneeY - shaftWidth * 0.42,
        )
        ..cubicTo(
          kneeX - lat * shaftWidth * 1.38,
          kneeY + shaftWidth * 0.28,
          kneeX - lat * shaftWidth * 0.48,
          kneeY + shaftWidth * 0.50,
          kneeX,
          kneeY + shaftWidth * 0.16,
        )
        // Intercondylar notch -> lateral condyle
        ..cubicTo(
          kneeX + lat * shaftWidth * 0.48,
          kneeY + shaftWidth * 0.50,
          kneeX + lat * shaftWidth * 1.36,
          kneeY + shaftWidth * 0.28,
          kneeX + lat * shaftWidth * 1.22,
          kneeY - shaftWidth * 0.42,
        )
        // Lateral shaft -> greater trochanter
        ..quadraticBezierTo(
          midX + lat * sw * 0.95,
          midY,
          trochX + lat * sw * 0.85,
          trochY + shaftWidth * 0.30,
        )
        ..cubicTo(
          trochX + lat * sw * 0.75,
          hipY - headR * 0.48,
          hipX + lat * shaftWidth * 0.72,
          hipY - headR * 0.40,
          hipX + lat * shaftWidth * 0.34,
          hipY - headR * 0.65,
        )
        ..quadraticBezierTo(
          hipX - lat * headR * 0.25,
          hipY - headR * 1.08,
          hipX - lat * headR * 0.72,
          hipY - headR * 0.55,
        )
        ..close();
    }

    final Path ridge =
        Path()
          ..moveTo(trochX, trochY + shaftWidth * 0.7)
          ..quadraticBezierTo(
            midX + lat * sw * 0.15,
            midY,
            kneeX + lat * sw * 0.18,
            kneeY - shaftWidth * 0.65,
          );

    NaturalBoneRenderer.drawArticularCartilage(
      canvas,
      Offset(hipX, hipY - headR * 0.1),
      headR * 0.92,
      headR * 0.92,
      isDark: isDark,
      opacity: opacity * 0.65,
    );
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      p,
      bounds: p.getBounds(),
      isDark: isDark,
      vertical: true,
      highlightRidge: ridge,
      opacity: opacity,
      strokeWidth: 1.05,
    );
    if (!truncated) {
      NaturalBoneRenderer.drawArticularCartilage(
        canvas,
        Offset(kneeX, kneeY + shaftWidth * 0.34),
        shaftWidth * 1.15,
        shaftWidth * 0.28,
        isDark: isDark,
        opacity: opacity * 0.72,
      );
    }
  }

  /// Rounded inverted-triangular sesamoid patella.
  static void drawPatella(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required bool isDark,
    double opacity = 1.0,
  }) {
    final Path p =
        Path()
          ..moveTo(center.dx - radius * 0.85, center.dy - radius * 0.58)
          ..quadraticBezierTo(
            center.dx,
            center.dy - radius * 0.98,
            center.dx + radius * 0.85,
            center.dy - radius * 0.58,
          )
          ..cubicTo(
            center.dx + radius * 0.98,
            center.dy + radius * 0.18,
            center.dx + radius * 0.38,
            center.dy + radius * 1.05,
            center.dx,
            center.dy + radius * 1.05,
          )
          ..cubicTo(
            center.dx - radius * 0.38,
            center.dy + radius * 1.05,
            center.dx - radius * 0.98,
            center.dy + radius * 0.18,
            center.dx - radius * 0.85,
            center.dy - radius * 0.58,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      p,
      bounds: p.getBounds(),
      isDark: isDark,
      opacity: opacity,
      strokeWidth: 0.95,
    );
  }

  /// Vertical standing tibia with bicondylar plateau, anterior tibial crest,
  /// and either medial malleolus or smoothly tapered residual distal tip.
  static void drawVerticalTibia(
    Canvas canvas, {
    required double kneeX,
    required double kneeY,
    required double distalY,
    required double shaftWidth,
    required bool isLateralLeft,
    required bool isDark,
    bool truncated = false,
    double opacity = 1.0,
  }) {
    final double lat = isLateralLeft ? -1.0 : 1.0;
    final double sw = shaftWidth * 0.50;
    final double midY = (kneeY + distalY) * 0.50;
    final double medialShift = -lat * shaftWidth * 0.25;

    final Path p = Path();
    p.moveTo(kneeX - lat * shaftWidth * 1.15, kneeY + shaftWidth * 0.05);
    p.quadraticBezierTo(
      kneeX,
      kneeY - shaftWidth * 0.22,
      kneeX + lat * shaftWidth * 1.12,
      kneeY + shaftWidth * 0.05,
    );
    p.cubicTo(
      kneeX + lat * shaftWidth * 1.05,
      kneeY + shaftWidth * 0.72,
      kneeX + lat * sw * 0.95,
      kneeY + shaftWidth * 1.15,
      kneeX + lat * sw * 0.88,
      midY,
    );
    if (truncated) {
      p.lineTo(kneeX + lat * sw * 0.80, distalY - shaftWidth * 0.45);
      p.quadraticBezierTo(
        kneeX,
        distalY + shaftWidth * 0.25,
        kneeX - lat * sw * 0.82,
        distalY - shaftWidth * 0.45,
      );
    } else {
      // Distal tibial plafond & medial malleolus flare
      p.lineTo(kneeX + lat * sw * 1.05, distalY - shaftWidth * 0.30);
      p.quadraticBezierTo(
        kneeX + lat * sw * 0.55,
        distalY + shaftWidth * 0.16,
        kneeX - lat * sw * 0.95,
        distalY + shaftWidth * 0.34,
      );
      p.quadraticBezierTo(
        kneeX - lat * shaftWidth * 0.88,
        distalY + shaftWidth * 0.12,
        kneeX - lat * sw * 0.95,
        distalY - shaftWidth * 0.45,
      );
    }
    p.quadraticBezierTo(
      kneeX - lat * sw * 0.92 + medialShift * 0.15,
      midY,
      kneeX - lat * shaftWidth * 1.08,
      kneeY + shaftWidth * 0.65,
    );
    p.close();

    final Path crest =
        Path()
          ..moveTo(kneeX, kneeY + shaftWidth * 0.9)
          ..quadraticBezierTo(
            kneeX + medialShift * 0.2,
            midY,
            kneeX,
            distalY - shaftWidth * 0.65,
          );
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      p,
      bounds: p.getBounds(),
      isDark: isDark,
      highlightRidge: crest,
      opacity: opacity,
      strokeWidth: 1.0,
    );
  }

  /// Slender lateral fibula with diamond head, constricted neck, and distal
  /// lateral malleolus.
  static void drawVerticalFibula(
    Canvas canvas, {
    required double fibX,
    required double headY,
    required double distalY,
    required double shaftWidth,
    required bool isLateralLeft,
    required bool isDark,
    bool truncated = false,
    double opacity = 1.0,
  }) {
    final double lat = isLateralLeft ? -1.0 : 1.0;
    final double fw = shaftWidth * 0.34;
    final double midY = (headY + distalY) * 0.5;
    final Path p =
        Path()
          ..moveTo(fibX, headY - shaftWidth * 0.45)
          ..quadraticBezierTo(
            fibX + lat * fw * 2.1,
            headY,
            fibX + lat * fw * 0.9,
            headY + shaftWidth * 0.62,
          )
          ..quadraticBezierTo(
            fibX + lat * fw * 0.95,
            midY,
            fibX + lat * (truncated ? fw * 0.72 : fw * 1.65),
            distalY - (truncated ? shaftWidth * 0.2 : shaftWidth * 0.08),
          )
          ..quadraticBezierTo(
            fibX,
            distalY + (truncated ? shaftWidth * 0.22 : shaftWidth * 0.65),
            fibX - lat * fw * 0.92,
            distalY - shaftWidth * 0.25,
          )
          ..quadraticBezierTo(
            fibX - lat * fw * 0.85,
            midY,
            fibX - lat * fw * 0.95,
            headY + shaftWidth * 0.62,
          )
          ..quadraticBezierTo(
            fibX - lat * fw * 1.85,
            headY,
            fibX,
            headY - shaftWidth * 0.45,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      p,
      bounds: p.getBounds(),
      isDark: isDark,
      opacity: opacity,
      strokeWidth: 0.9,
    );
  }

  /// Natural horizontal distal femur condyles (for side-lying BK diagrams).
  static void drawHorizontalDistalFemur(
    Canvas canvas, {
    required double proximalX,
    required double jointX,
    required double midY,
    required double maxHalfH,
    required bool isDark,
  }) {
    final Path p =
        Path()
          ..moveTo(proximalX, midY - maxHalfH * 0.34)
          ..cubicTo(
            proximalX - (proximalX - jointX) * 0.42,
            midY - maxHalfH * 0.40,
            jointX + (proximalX - jointX) * 0.24,
            midY - maxHalfH * 0.66,
            jointX,
            midY - maxHalfH * 0.42,
          )
          ..cubicTo(
            jointX - (proximalX - jointX) * 0.14,
            midY - maxHalfH * 0.12,
            jointX - (proximalX - jointX) * 0.12,
            midY + maxHalfH * 0.20,
            jointX + (proximalX - jointX) * 0.06,
            midY + maxHalfH * 0.44,
          )
          ..cubicTo(
            jointX + (proximalX - jointX) * 0.28,
            midY + maxHalfH * 0.62,
            proximalX - (proximalX - jointX) * 0.42,
            midY + maxHalfH * 0.38,
            proximalX,
            midY + maxHalfH * 0.34,
          )
          ..close();
    NaturalBoneRenderer.drawArticularCartilage(
      canvas,
      Offset(jointX, midY),
      (proximalX - jointX) * 0.10,
      maxHalfH * 0.44,
      isDark: isDark,
    );
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      p,
      bounds: p.getBounds(),
      isDark: isDark,
      vertical: false,
    );
  }

  /// Natural horizontal proximal femur (head, neck, trochanter, tapered shaft)
  /// for AK circumferential diagrams.
  static void drawHorizontalProximalFemur(
    Canvas canvas, {
    required double headX,
    required double distalX,
    required double midY,
    required double maxHalfH,
    required bool isDark,
  }) {
    final double span = headX - distalX;
    final Path p =
        Path()
          ..moveTo(headX, midY - maxHalfH * 0.24)
          ..cubicTo(
            headX - span * 0.08,
            midY - maxHalfH * 0.32,
            headX - span * 0.16,
            midY - maxHalfH * 0.56,
            headX - span * 0.26,
            midY - maxHalfH * 0.40,
          )
          ..cubicTo(
            headX - span * 0.38,
            midY - maxHalfH * 0.22,
            distalX + span * 0.18,
            midY - maxHalfH * 0.20,
            distalX,
            midY - maxHalfH * 0.13,
          )
          ..quadraticBezierTo(
            distalX - span * 0.05,
            midY,
            distalX,
            midY + maxHalfH * 0.14,
          )
          ..cubicTo(
            distalX + span * 0.22,
            midY + maxHalfH * 0.22,
            headX - span * 0.32,
            midY + maxHalfH * 0.22,
            headX - span * 0.14,
            midY + maxHalfH * 0.38,
          )
          ..cubicTo(
            headX - span * 0.02,
            midY + maxHalfH * 0.34,
            headX + span * 0.04,
            midY + maxHalfH * 0.06,
            headX,
            midY - maxHalfH * 0.24,
          )
          ..close();

    final Path ridge =
        Path()
          ..moveTo(headX - span * 0.28, midY - maxHalfH * 0.16)
          ..quadraticBezierTo(
            distalX + span * 0.32,
            midY - maxHalfH * 0.04,
            distalX + span * 0.04,
            midY - maxHalfH * 0.03,
          );
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      p,
      bounds: p.getBounds(),
      isDark: isDark,
      vertical: false,
      highlightRidge: ridge,
    );
  }

  /// Natural horizontal tibia with flared plateau, tibial tuberosity, and
  /// anterior crest highlight.
  static void drawHorizontalTibia(
    Canvas canvas, {
    required double proximalX,
    required double distalX,
    required double midY,
    required double maxHalfH,
    required bool isDark,
    bool truncated = true,
  }) {
    final double span = proximalX - distalX;
    final Path p =
        Path()
          ..moveTo(proximalX, midY - maxHalfH * 0.22)
          ..cubicTo(
            proximalX - span * 0.06,
            midY - maxHalfH * 0.42,
            proximalX - span * 0.20,
            midY - maxHalfH * 0.34,
            proximalX - span * 0.30,
            midY - maxHalfH * 0.20,
          )
          ..quadraticBezierTo(
            distalX + span * 0.32,
            midY - maxHalfH * 0.16,
            distalX,
            midY - (truncated ? maxHalfH * 0.14 : maxHalfH * 0.22),
          )
          ..quadraticBezierTo(
            distalX - span * 0.05,
            midY,
            distalX,
            midY + (truncated ? maxHalfH * 0.15 : maxHalfH * 0.24),
          )
          ..quadraticBezierTo(
            distalX + span * 0.34,
            midY + maxHalfH * 0.18,
            proximalX - span * 0.28,
            midY + maxHalfH * 0.26,
          )
          ..cubicTo(
            proximalX - span * 0.16,
            midY + maxHalfH * 0.44,
            proximalX - span * 0.04,
            midY + maxHalfH * 0.36,
            proximalX,
            midY + maxHalfH * 0.22,
          )
          ..close();

    final Path ridge =
        Path()
          ..moveTo(proximalX - span * 0.10, midY - maxHalfH * 0.09)
          ..quadraticBezierTo(
            distalX + span * 0.40,
            midY - maxHalfH * 0.06,
            distalX + span * 0.05,
            midY - maxHalfH * 0.04,
          );
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      p,
      bounds: p.getBounds(),
      isDark: isDark,
      vertical: false,
      highlightRidge: ridge,
    );
  }

  /// Natural horizontal fibula with bulbous head, narrow neck, and slender shaft.
  static void drawHorizontalFibula(
    Canvas canvas, {
    required double proximalX,
    required double distalX,
    required double y,
    required double maxHalfH,
    required bool isDark,
  }) {
    final double span = proximalX - distalX;
    final Path p =
        Path()
          ..moveTo(proximalX, y - maxHalfH * 0.06)
          ..cubicTo(
            proximalX - span * 0.06,
            y - maxHalfH * 0.20,
            proximalX - span * 0.18,
            y - maxHalfH * 0.18,
            proximalX - span * 0.24,
            y - maxHalfH * 0.06,
          )
          ..lineTo(distalX, y - maxHalfH * 0.04)
          ..quadraticBezierTo(
            distalX - span * 0.04,
            y + maxHalfH * 0.01,
            distalX,
            y + maxHalfH * 0.06,
          )
          ..lineTo(proximalX - span * 0.24, y + maxHalfH * 0.07)
          ..cubicTo(
            proximalX - span * 0.16,
            y + maxHalfH * 0.14,
            proximalX - span * 0.05,
            y + maxHalfH * 0.13,
            proximalX,
            y + maxHalfH * 0.06,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      p,
      bounds: p.getBounds(),
      isDark: isDark,
      vertical: false,
      strokeWidth: 0.95,
    );
  }

  /// Natural lateral/profile foot skeleton (talus, calcaneus, midfoot, rays).
  static void drawNaturalFootProfile(
    Canvas canvas, {
    required Offset ankleCenter,
    required double length,
    required double height,
    required bool isDark,
  }) {
    final double x = ankleCenter.dx;
    final double y = ankleCenter.dy;
    // Calcaneus + midfoot + metatarsal arch
    final Path calc =
        Path()
          ..moveTo(x + length * 0.34, y - height * 0.18)
          ..quadraticBezierTo(
            x + length * 0.44,
            y + height * 0.34,
            x - length * 0.06,
            y + height * 0.56,
          )
          ..quadraticBezierTo(
            x - length * 0.56,
            y + height * 0.42,
            x - length * 0.68,
            y + height * 0.04,
          )
          ..quadraticBezierTo(
            x - length * 0.72,
            y - height * 0.26,
            x - length * 0.20,
            y - height * 0.28,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      calc,
      bounds: calc.getBounds(),
      isDark: isDark,
      vertical: false,
      strokeWidth: 1.0,
    );
  }

  /// Natural anterior vertebra with waisted body, transverse & spinous processes.
  static void drawNaturalVertebra(
    Canvas canvas, {
    required Offset center,
    required double width,
    required double height,
    required bool isDark,
    double opacity = 1.0,
  }) {
    final double hw = width / 2;
    final double hh = height / 2;
    final double cx = center.dx;
    final double cy = center.dy;
    final Path v =
        Path()
          ..moveTo(cx - hw * 0.78, cy - hh * 0.85)
          ..quadraticBezierTo(
            cx,
            cy - hh * 0.65,
            cx + hw * 0.78,
            cy - hh * 0.85,
          )
          ..quadraticBezierTo(
            cx + hw * 1.18,
            cy - hh * 0.18,
            cx + hw * 0.78,
            cy + hh * 0.85,
          )
          ..quadraticBezierTo(
            cx,
            cy + hh * 0.68,
            cx - hw * 0.78,
            cy + hh * 0.85,
          )
          ..quadraticBezierTo(
            cx - hw * 1.18,
            cy - hh * 0.18,
            cx - hw * 0.78,
            cy - hh * 0.85,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      v,
      bounds: v.getBounds(),
      isDark: isDark,
      vertical: false,
      opacity: opacity,
      strokeWidth: 0.9,
    );
  }

  /// Sculpted organic standing leg silhouette (quads -> knee -> calf -> Achilles -> ankle).
  static Path buildNaturalStandingLegContour({
    required double centerX,
    required double hipY,
    required double kneeY,
    required double distalY,
    required double thighHalfW,
    required bool isLateralLeft,
    bool truncated = false,
  }) {
    final double lat = isLateralLeft ? -1.0 : 1.0;
    final double h = distalY - hipY;
    final double calfY = hipY + (kneeY - hipY) + (distalY - kneeY) * 0.34;
    final double ankleW = thighHalfW * 0.42;
    final double kneeW = thighHalfW * 0.72;
    final double calfW = thighHalfW * 0.80;

    final Path p = Path();
    // Lateral contour descending from greater trochanter
    p.moveTo(centerX + lat * thighHalfW * 1.08, hipY - h * 0.02);
    p.cubicTo(
      centerX + lat * thighHalfW * 1.14,
      hipY + (kneeY - hipY) * 0.36,
      centerX + lat * thighHalfW * 0.88,
      kneeY - (kneeY - hipY) * 0.25,
      centerX + lat * kneeW * 0.96,
      kneeY,
    );
    if (truncated && distalY <= kneeY + (h * 0.06)) {
      // AK rounded residual stump
      p.quadraticBezierTo(
        centerX,
        distalY + thighHalfW * 0.58,
        centerX - lat * thighHalfW * 0.78,
        distalY - thighHalfW * 0.16,
      );
    } else if (truncated) {
      // BK rounded residual calf stump
      p.cubicTo(
        centerX + lat * calfW * 1.02,
        math.min(calfY, distalY - thighHalfW * 0.35),
        centerX + lat * calfW * 0.88,
        distalY - thighHalfW * 0.25,
        centerX + lat * calfW * 0.62,
        distalY - thighHalfW * 0.05,
      );
      p.quadraticBezierTo(
        centerX,
        distalY + thighHalfW * 0.52,
        centerX - lat * calfW * 0.62,
        distalY - thighHalfW * 0.05,
      );
      p.cubicTo(
        centerX - lat * calfW * 0.88,
        distalY - thighHalfW * 0.25,
        centerX - lat * calfW * 1.00,
        math.min(calfY, distalY - thighHalfW * 0.35),
        centerX - lat * kneeW * 0.96,
        kneeY,
      );
    } else {
      // Full lower leg with gastrocnemius belly & tapered ankle
      p.cubicTo(
        centerX + lat * calfW * 1.08,
        calfY,
        centerX + lat * ankleW * 1.32,
        distalY - (distalY - kneeY) * 0.18,
        centerX + lat * ankleW * 0.96,
        distalY - thighHalfW * 0.18,
      );
      // Natural heel/foot contour
      p.quadraticBezierTo(
        centerX + lat * ankleW * 1.55,
        distalY + thighHalfW * 0.28,
        centerX + lat * ankleW * 0.25,
        distalY + thighHalfW * 0.36,
      );
      p.quadraticBezierTo(
        centerX - lat * ankleW * 0.95,
        distalY + thighHalfW * 0.26,
        centerX - lat * ankleW * 0.92,
        distalY - thighHalfW * 0.18,
      );
      p.cubicTo(
        centerX - lat * ankleW * 1.24,
        distalY - (distalY - kneeY) * 0.18,
        centerX - lat * calfW * 1.00,
        calfY,
        centerX - lat * kneeW * 0.94,
        kneeY,
      );
    }
    // Medial thigh ascending toward groin
    p.cubicTo(
      centerX - lat * thighHalfW * 0.84,
      kneeY - (kneeY - hipY) * 0.28,
      centerX - lat * thighHalfW * 1.02,
      hipY + (kneeY - hipY) * 0.32,
      centerX - lat * thighHalfW * 0.72,
      hipY + h * 0.04,
    );
    p.close();
    return p;
  }

  /// Sculpted organic torso silhouette (shoulders -> ribcage -> waist -> iliac crest).
  static Path buildNaturalTorsoContour({
    required double centerX,
    required double topY,
    required double bottomY,
    required double shoulderHalfW,
  }) {
    final double h = bottomY - topY;
    final double waistW = shoulderHalfW * 0.76;
    final double hipW = shoulderHalfW * 0.92;
    return Path()
      ..moveTo(centerX - shoulderHalfW * 0.34, topY)
      ..quadraticBezierTo(
        centerX - shoulderHalfW * 0.94,
        topY + h * 0.06,
        centerX - shoulderHalfW,
        topY + h * 0.20,
      )
      ..cubicTo(
        centerX - shoulderHalfW * 0.96,
        topY + h * 0.44,
        centerX - waistW,
        topY + h * 0.60,
        centerX - hipW,
        topY + h * 0.84,
      )
      ..quadraticBezierTo(
        centerX - hipW * 0.82,
        bottomY + h * 0.04,
        centerX,
        bottomY,
      )
      ..quadraticBezierTo(
        centerX + hipW * 0.82,
        bottomY + h * 0.04,
        centerX + hipW,
        topY + h * 0.84,
      )
      ..cubicTo(
        centerX + waistW,
        topY + h * 0.60,
        centerX + shoulderHalfW * 0.96,
        topY + h * 0.44,
        centerX + shoulderHalfW,
        topY + h * 0.20,
      )
      ..quadraticBezierTo(
        centerX + shoulderHalfW * 0.94,
        topY + h * 0.06,
        centerX + shoulderHalfW * 0.34,
        topY,
      )
      ..close();
  }

  /// Crisp anterior/three-quarter intact standing foot (malleoli, tarsal arch,
  /// metatarsal rays, and toes resting cleanly on the floor line).
  static void drawNaturalStandingFoot(
    Canvas canvas, {
    required double ankleX,
    required double floorY,
    required double footWidth,
    required bool isLateralLeft,
    required bool isDark,
    double opacity = 1.0,
  }) {
    final double lat = isLateralLeft ? -1.0 : 1.0;
    final double ankleY = floorY - footWidth * 0.72;

    // Soft-tissue plantar & dorsal envelope
    final Path footEnv =
        Path()
          ..moveTo(ankleX - lat * footWidth * 0.42, ankleY - footWidth * 0.14)
          ..quadraticBezierTo(
            ankleX - lat * footWidth * 0.56,
            floorY - footWidth * 0.18,
            ankleX - lat * footWidth * 0.32,
            floorY + 1,
          )
          ..lineTo(ankleX + lat * footWidth * 0.74, floorY + 1)
          ..cubicTo(
            ankleX + lat * footWidth * 0.94,
            floorY - footWidth * 0.05,
            ankleX + lat * footWidth * 0.90,
            floorY - footWidth * 0.30,
            ankleX + lat * footWidth * 0.56,
            floorY - footWidth * 0.42,
          )
          ..quadraticBezierTo(
            ankleX + lat * footWidth * 0.42,
            ankleY + footWidth * 0.05,
            ankleX + lat * footWidth * 0.40,
            ankleY - footWidth * 0.14,
          )
          ..close();

    NaturalBoneRenderer.drawSculptedTissue(
      canvas,
      footEnv,
      bounds: footEnv.getBounds(),
      isDark: isDark,
      vertical: false,
      isGhost: opacity < 0.65,
    );

    // Subtle ankle talar dome + malleoli cartilage
    NaturalBoneRenderer.drawArticularCartilage(
      canvas,
      Offset(ankleX, ankleY + footWidth * 0.08),
      footWidth * 0.30,
      footWidth * 0.12,
      isDark: isDark,
      opacity: opacity * 0.75,
    );

    // 5 natural metatarsal / toe rays fanning toward lateral side
    final Paint rayPaint =
        Paint()
          ..color = (isDark ? const Color(0xFFE3D8C3) : const Color(0xFF9C8B72))
              .withValues(alpha: 0.72 * opacity)
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

    for (int i = 0; i < 5; i++) {
      final double t = i / 4.0;
      final double sx = ankleX + lat * footWidth * (-0.16 + t * 0.46);
      final double ex = ankleX + lat * footWidth * (-0.22 + t * 0.92);
      final double ey = floorY - footWidth * (0.09 + (i == 0 ? 0.02 : 0.01));
      rayPaint.strokeWidth = i == 0 ? 2.6 : 1.7;
      canvas.drawLine(
        Offset(sx, ankleY + footWidth * 0.24),
        Offset(ex, ey),
        rayPaint,
      );
    }

    // Heel / calcaneal base hint
    final Path heel =
        Path()..addOval(
          Rect.fromCenter(
            center: Offset(
              ankleX - lat * footWidth * 0.04,
              floorY - footWidth * 0.20,
            ),
            width: footWidth * 0.46,
            height: footWidth * 0.28,
          ),
        );
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      heel,
      bounds: heel.getBounds(),
      isDark: isDark,
      vertical: false,
      opacity: opacity * 0.78,
      strokeWidth: 0.85,
    );
  }

  /// High-detail lateral-profile 90° plantigrade intact foot osteology
  /// (talus trochlea + neck, calcaneus heel tuberosity, tarsal keystone arch,
  /// metatarsal shafts & MTH heads, and hallux/lesser phalanges) for AFO, KAFO,
  /// HKAFO, and Caliper horizontal diagrams.
  ///
  /// Coordinate frame (proximal leg extends to +X / right, ankle mortise at
  /// `(ankleX, ankleY)`):
  /// - Posterior / plantar heel sits at `(ankleX - heelBack, ankleY + heelDrop)`.
  /// - Anterior / dorsal instep curves upward-left from `(ankleX, ankleY - shinHalf)`.
  /// - Forefoot / toes rise upward (~78°–85° plantigrade) toward `(ankleX - toeBack, ankleY - footReach)`.
  static void drawHorizontalIntactFoot(
    Canvas canvas, {
    required double ankleX,
    required double ankleY,
    required double footLength,
    required double footHeight,
    required bool isDark,
    bool drawTissueEnvelope = false,
  }) {
    // Use proportional clinical foot geometry relative to ankle mortise:
    // footHeight ≈ shin half-height (~36-44 px), footLength ≈ total upward reach (~95-115 px).
    final double reach = math.max(footLength, footHeight * 2.35);
    final double depth = math.max(footHeight * 1.15, reach * 0.42);

    if (drawTissueEnvelope) {
      final Path tissue = buildHorizontalFootContour(
        ankleX: ankleX,
        ankleY: ankleY,
        shinHalfH: footHeight * 0.56,
        footReach: reach,
        footDepth: depth,
      );
      NaturalBoneRenderer.drawSculptedTissue(
        canvas,
        tissue,
        bounds: tissue.getBounds(),
        isDark: isDark,
        vertical: false,
      );
    }

    // 1. Calcaneus (posterior/plantar heel bone with calcaneal tuberosity)
    final Path calcaneus =
        Path()
          ..moveTo(ankleX + depth * 0.04, ankleY + footHeight * 0.16)
          ..cubicTo(
            ankleX - depth * 0.24,
            ankleY + footHeight * 0.12,
            ankleX - depth * 0.62,
            ankleY + footHeight * 0.18,
            ankleX - depth * 0.78,
            ankleY + footHeight * 0.44,
          )
          ..cubicTo(
            ankleX - depth * 0.88,
            ankleY + footHeight * 0.64,
            ankleX - depth * 0.72,
            ankleY + footHeight * 0.86,
            ankleX - depth * 0.42,
            ankleY + footHeight * 0.84,
          )
          ..cubicTo(
            ankleX - depth * 0.10,
            ankleY + footHeight * 0.82,
            ankleX + depth * 0.16,
            ankleY + footHeight * 0.62,
            ankleX + depth * 0.14,
            ankleY + footHeight * 0.34,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      calcaneus,
      bounds: calcaneus.getBounds(),
      isDark: isDark,
      vertical: false,
      strokeWidth: 0.95,
    );

    // 2. Talus (trochlear dome seated in tibial mortise + anterior talar neck/head)
    final Path talus =
        Path()
          ..moveTo(ankleX + depth * 0.12, ankleY - footHeight * 0.18)
          ..cubicTo(
            ankleX + depth * 0.14,
            ankleY + footHeight * 0.18,
            ankleX - depth * 0.16,
            ankleY + footHeight * 0.24,
            ankleX - depth * 0.34,
            ankleY + footHeight * 0.06,
          )
          ..cubicTo(
            ankleX - depth * 0.46,
            ankleY - footHeight * 0.12,
            ankleX - depth * 0.40,
            ankleY - footHeight * 0.42,
            ankleX - depth * 0.20,
            ankleY - footHeight * 0.50,
          )
          ..cubicTo(
            ankleX - depth * 0.02,
            ankleY - footHeight * 0.54,
            ankleX + depth * 0.10,
            ankleY - footHeight * 0.36,
            ankleX + depth * 0.12,
            ankleY - footHeight * 0.18,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      talus,
      bounds: talus.getBounds(),
      isDark: isDark,
      vertical: false,
      strokeWidth: 0.95,
    );

    // Talocrural (ankle) articular cartilage highlight
    NaturalBoneRenderer.drawArticularCartilage(
      canvas,
      Offset(ankleX + depth * 0.10, ankleY - footHeight * 0.04),
      depth * 0.10,
      footHeight * 0.22,
      isDark: isDark,
    );

    // 3. Midfoot Tarsals (Navicular + Cuneiforms + Cuboid arch keystone)
    final Path tarsals =
        Path()
          ..moveTo(ankleX - depth * 0.24, ankleY - footHeight * 0.44)
          ..cubicTo(
            ankleX - depth * 0.52,
            ankleY - footHeight * 0.40,
            ankleX - depth * 0.72,
            ankleY - footHeight * 0.10,
            ankleX - depth * 0.66,
            ankleY + footHeight * 0.12,
          )
          ..cubicTo(
            ankleX - depth * 0.54,
            ankleY + footHeight * 0.20,
            ankleX - depth * 0.36,
            ankleY + footHeight * 0.08,
            ankleX - depth * 0.36,
            ankleY - footHeight * 0.16,
          )
          ..cubicTo(
            ankleX - depth * 0.36,
            ankleY - footHeight * 0.32,
            ankleX - depth * 0.48,
            ankleY - footHeight * 0.54,
            ankleX - depth * 0.58,
            ankleY - footHeight * 0.72,
          )
          ..quadraticBezierTo(
            ankleX - depth * 0.34,
            ankleY - footHeight * 0.78,
            ankleX - depth * 0.20,
            ankleY - footHeight * 0.56,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      tarsals,
      bounds: tarsals.getBounds(),
      isDark: isDark,
      vertical: false,
      strokeWidth: 0.85,
    );

    // 4. Metatarsals (layered plantar/lateral ray + primary stout 1st metatarsal)
    void drawBoneRay(
      Offset p0,
      Offset p1,
      double w0,
      double w1, {
      double opacity = 1.0,
    }) {
      final Offset d = p1 - p0;
      final double len = math.max(1.0, d.distance);
      final Offset n = Offset(-d.dy / len, d.dx / len);
      final Offset mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      final double wMid = math.min(w0, w1) * 0.72;
      final Path ray =
          Path()
            ..moveTo(p0.dx + n.dx * w0, p0.dy + n.dy * w0)
            ..quadraticBezierTo(
              mid.dx + n.dx * wMid,
              mid.dy + n.dy * wMid,
              p1.dx + n.dx * w1,
              p1.dy + n.dy * w1,
            )
            ..arcToPoint(
              Offset(p1.dx - n.dx * w1, p1.dy - n.dy * w1),
              radius: Radius.circular(w1 * 1.1),
            )
            ..quadraticBezierTo(
              mid.dx - n.dx * wMid,
              mid.dy - n.dy * wMid,
              p0.dx - n.dx * w0,
              p0.dy - n.dy * w0,
            )
            ..arcToPoint(
              Offset(p0.dx + n.dx * w0, p0.dy + n.dy * w0),
              radius: Radius.circular(w0 * 1.1),
            )
            ..close();
      NaturalBoneRenderer.drawNaturalBone(
        canvas,
        ray,
        bounds: ray.getBounds(),
        isDark: isDark,
        vertical: true,
        opacity: opacity,
        strokeWidth: 0.8,
      );
    }

    // Secondary metatarsal ray (background)
    final Offset mt2Base = Offset(ankleX - depth * 0.56, ankleY - reach * 0.20);
    final Offset mt2Head = Offset(ankleX - depth * 0.86, ankleY - reach * 0.62);
    drawBoneRay(
      mt2Base,
      mt2Head,
      footHeight * 0.085,
      footHeight * 0.095,
      opacity: 0.78,
    );

    // Primary stout 1st metatarsal (dorsal-medial arch to 1st MTH ball)
    final Offset mt1Base = Offset(ankleX - depth * 0.42, ankleY - reach * 0.26);
    final Offset mt1Head = Offset(ankleX - depth * 0.78, ankleY - reach * 0.69);
    drawBoneRay(mt1Base, mt1Head, footHeight * 0.125, footHeight * 0.135);

    // 5. Phalanges (proximal & distal hallux + subtle lesser toe ray)
    final Offset proxTip = Offset(ankleX - depth * 0.90, ankleY - reach * 0.87);
    final Offset distTip = Offset(ankleX - depth * 0.98, ankleY - reach * 0.99);
    drawBoneRay(
      Offset(mt1Head.dx - depth * 0.03, mt1Head.dy - reach * 0.03),
      proxTip,
      footHeight * 0.095,
      footHeight * 0.08,
    );
    drawBoneRay(
      Offset(proxTip.dx - depth * 0.02, proxTip.dy - reach * 0.02),
      distTip,
      footHeight * 0.072,
      footHeight * 0.055,
    );

    // Subtle sesamoid + MTP joint cartilage dot
    NaturalBoneRenderer.drawArticularCartilage(
      canvas,
      mt1Head,
      footHeight * 0.10,
      footHeight * 0.10,
      isDark: isDark,
    );
  }

  /// Standalone foot contour path helper (matches the seamless L-shaped leg+foot
  /// silhouette used in AFO/KAFO/HKAFO/Caliper diagrams).
  static Path buildHorizontalFootContour({
    required double ankleX,
    required double ankleY,
    required double shinHalfH,
    required double footReach,
    required double footDepth,
  }) {
    return Path()
      ..moveTo(ankleX + footDepth * 0.16, ankleY - shinHalfH)
      // Anterior ankle crease -> smooth dorsal instep -> dorsal forefoot
      ..cubicTo(
        ankleX - footDepth * 0.06,
        ankleY - shinHalfH * 1.05,
        ankleX - footDepth * 0.24,
        ankleY - footReach * 0.48,
        ankleX - footDepth * 0.58,
        ankleY - footReach * 0.82,
      )
      // Dorsal toes -> rounded great toe tip
      ..cubicTo(
        ankleX - footDepth * 0.78,
        ankleY - footReach * 1.04,
        ankleX - footDepth * 1.04,
        ankleY - footReach * 1.14,
        ankleX - footDepth * 1.14,
        ankleY - footReach * 0.98,
      )
      // Plantar toe pad -> forefoot MTH ball -> plantar medial arch
      ..cubicTo(
        ankleX - footDepth * 1.22,
        ankleY - footReach * 0.80,
        ankleX - footDepth * 1.06,
        ankleY - footReach * 0.56,
        ankleX - footDepth * 0.96,
        ankleY - footReach * 0.28,
      )
      ..cubicTo(
        ankleX - footDepth * 0.88,
        ankleY - footReach * 0.02,
        ankleX - footDepth * 1.02,
        ankleY + shinHalfH * 0.74,
        ankleX - footDepth * 0.86,
        ankleY + shinHalfH * 1.28,
      )
      // Rounded posterior heel pad -> Achilles tendon concavity -> calf
      ..cubicTo(
        ankleX - footDepth * 0.66,
        ankleY + shinHalfH * 1.66,
        ankleX - footDepth * 0.18,
        ankleY + shinHalfH * 1.48,
        ankleX + footDepth * 0.16,
        ankleY + shinHalfH,
      )
      ..close();
  }

  /// Natural horizontal upper limb silhouette & osteological bones (humerus,
  /// hooked-olecranon ulna, bowed radius). Ends in an intact articulated hand
  /// for orthotics (`isIntactHand: true`) or a rounded residual limb for
  /// Draws a **SINGLE humerus bone** (proximal humeral head on right, single
  /// diaphysis shaft, rounded truncation for AE/Sarmiento OR bulbous
  /// epicondyles for Elbow Disarticulation). Never draws radius or ulna!
  static void drawHorizontalSingleHumerus(
    Canvas canvas, {
    required double proximalX,
    required double distalX,
    required double midY,
    required double maxHalfH,
    required bool isDark,
    bool bulbousEpicondyles = false,
  }) {
    final double span = proximalX - distalX;
    final double shaftHalf = maxHalfH * 0.16;
    final double headR = maxHalfH * 0.30;
    final double endHalf =
        bulbousEpicondyles ? maxHalfH * 0.32 : shaftHalf * 1.05;

    final Path humerus =
        Path()
          ..moveTo(proximalX - headR * 0.65, midY - shaftHalf * 1.15)
          ..cubicTo(
            proximalX - headR * 0.1,
            midY - headR * 1.25,
            proximalX + headR * 0.25,
            midY - headR * 0.6,
            proximalX + headR * 0.12,
            midY + headR * 0.1,
          )
          ..cubicTo(
            proximalX,
            midY + headR * 0.92,
            proximalX - headR * 0.65,
            midY + headR * 0.95,
            proximalX - headR * 1.05,
            midY + shaftHalf * 1.12,
          )
          ..cubicTo(
            proximalX - span * 0.48,
            midY + shaftHalf * 1.05,
            distalX + span * 0.18,
            midY + endHalf * 1.05,
            distalX + span * 0.04,
            midY + endHalf,
          )
          ..cubicTo(
            distalX - maxHalfH * 0.08,
            midY + endHalf * 0.65,
            distalX - maxHalfH * 0.08,
            midY - endHalf * 0.65,
            distalX + span * 0.04,
            midY - endHalf,
          )
          ..cubicTo(
            distalX + span * 0.18,
            midY - endHalf * 1.05,
            proximalX - span * 0.48,
            midY - shaftHalf * 1.05,
            proximalX - headR * 0.65,
            midY - shaftHalf * 1.15,
          )
          ..close();

    NaturalBoneRenderer.drawArticularCartilage(
      canvas,
      Offset(proximalX - headR * 0.18, midY - headR * 0.12),
      headR * 0.36,
      headR * 0.72,
      isDark: isDark,
    );
    if (bulbousEpicondyles) {
      NaturalBoneRenderer.drawArticularCartilage(
        canvas,
        Offset(distalX, midY),
        maxHalfH * 0.10,
        endHalf * 0.85,
        isDark: isDark,
      );
    }
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      humerus,
      bounds: humerus.getBounds(),
      isDark: isDark,
      vertical: false,
    );
  }

  /// prosthetics (`isIntactHand: false`).
  static void drawHorizontalUpperLimb(
    Canvas canvas, {
    required double proximalX,
    required double elbowX,
    required double distalX,
    required double midY,
    required double maxHalfH,
    required bool isIntactHand,
    required bool isDark,
  }) {
    // Distal humerus with spherical capitellum/trochlea flare
    final Path humerus =
        Path()
          ..moveTo(proximalX, midY - maxHalfH * 0.19)
          ..cubicTo(
            proximalX - (proximalX - elbowX) * 0.42,
            midY - maxHalfH * 0.22,
            elbowX + (proximalX - elbowX) * 0.22,
            midY - maxHalfH * 0.36,
            elbowX,
            midY - maxHalfH * 0.24,
          )
          ..cubicTo(
            elbowX - (proximalX - elbowX) * 0.12,
            midY - maxHalfH * 0.06,
            elbowX - (proximalX - elbowX) * 0.12,
            midY + maxHalfH * 0.10,
            elbowX,
            midY + maxHalfH * 0.28,
          )
          ..cubicTo(
            elbowX + (proximalX - elbowX) * 0.22,
            midY + maxHalfH * 0.38,
            proximalX - (proximalX - elbowX) * 0.42,
            midY + maxHalfH * 0.22,
            proximalX,
            midY + maxHalfH * 0.19,
          )
          ..close();

    NaturalBoneRenderer.drawArticularCartilage(
      canvas,
      Offset(elbowX - 2, midY + maxHalfH * 0.02),
      (proximalX - elbowX) * 0.08,
      maxHalfH * 0.28,
      isDark: isDark,
    );
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      humerus,
      bounds: humerus.getBounds(),
      isDark: isDark,
      vertical: false,
    );

    final double forearmEnd =
        isIntactHand ? distalX + (elbowX - distalX) * 0.28 : distalX;
    final double faSpan = elbowX - forearmEnd;

    // Hooked olecranon ulna (medial/inferior)
    final Path ulna =
        Path()
          ..moveTo(elbowX + 2, midY + maxHalfH * 0.08)
          ..cubicTo(
            elbowX - faSpan * 0.06,
            midY + maxHalfH * 0.02,
            elbowX - faSpan * 0.22,
            midY + maxHalfH * 0.10,
            elbowX - faSpan * 0.48,
            midY + maxHalfH * 0.13,
          )
          ..lineTo(forearmEnd, midY + maxHalfH * 0.10)
          ..quadraticBezierTo(
            forearmEnd - faSpan * 0.04,
            midY + maxHalfH * 0.17,
            forearmEnd,
            midY + maxHalfH * 0.23,
          )
          ..lineTo(elbowX - faSpan * 0.20, midY + maxHalfH * 0.26)
          ..cubicTo(
            elbowX - faSpan * 0.04,
            midY + maxHalfH * 0.36,
            elbowX + 4,
            midY + maxHalfH * 0.32,
            elbowX + 2,
            midY + maxHalfH * 0.08,
          )
          ..close();

    // Bowed radius with discoid proximal head & flared distal styloid
    final Path radius =
        Path()
          ..moveTo(elbowX - faSpan * 0.03, midY - maxHalfH * 0.22)
          ..cubicTo(
            elbowX - faSpan * 0.12,
            midY - maxHalfH * 0.14,
            elbowX - faSpan * 0.28,
            midY - maxHalfH * 0.20,
            elbowX - faSpan * 0.56,
            midY - maxHalfH * 0.18,
          )
          ..lineTo(forearmEnd, midY - maxHalfH * 0.22)
          ..quadraticBezierTo(
            forearmEnd - faSpan * 0.04,
            midY - maxHalfH * 0.13,
            forearmEnd,
            midY - maxHalfH * 0.05,
          )
          ..quadraticBezierTo(
            elbowX - faSpan * 0.50,
            midY - maxHalfH * 0.06,
            elbowX - faSpan * 0.14,
            midY - maxHalfH * 0.05,
          )
          ..quadraticBezierTo(
            elbowX - faSpan * 0.02,
            midY - maxHalfH * 0.08,
            elbowX - faSpan * 0.03,
            midY - maxHalfH * 0.22,
          )
          ..close();

    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      ulna,
      bounds: ulna.getBounds(),
      isDark: isDark,
      vertical: false,
      strokeWidth: 0.95,
    );
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      radius,
      bounds: radius.getBounds(),
      isDark: isDark,
      vertical: false,
      strokeWidth: 0.95,
    );

    if (isIntactHand) {
      final double handLen = forearmEnd - distalX;
      // Carpal cluster
      final Path carpals =
          Path()..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(forearmEnd - handLen * 0.14, midY),
                width: handLen * 0.24,
                height: maxHalfH * 0.42,
              ),
              const Radius.circular(5),
            ),
          );
      NaturalBoneRenderer.drawNaturalBone(
        canvas,
        carpals,
        bounds: carpals.getBounds(),
        isDark: isDark,
        vertical: false,
        strokeWidth: 0.9,
      );

      // Metacarpals & phalanges (4 fingers + abducted thumb)
      final Paint fingerBone =
          Paint()
            ..color =
                (isDark ? const Color(0xFFE3D8C3) : const Color(0xFFCBBBA2))
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke;
      final Paint fingerOutline =
          Paint()
            ..color =
                (isDark ? const Color(0xFF7D6F5B) : const Color(0xFF786955))
            ..strokeWidth = 4.6
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke;

      final List<(double, double)> rays = <(double, double)>[
        (-0.34, 0.72), // Thumb
        (-0.22, 0.94), // Index
        (-0.04, 1.00), // Middle
        (0.14, 0.92), // Ring
        (0.30, 0.76), // Little
      ];
      for (int i = 0; i < rays.length; i++) {
        final double yFrac = rays[i].$1;
        final double lenFrac = rays[i].$2;
        final Offset s = Offset(
          forearmEnd - handLen * (i == 0 ? 0.18 : 0.24),
          midY + maxHalfH * yFrac * 0.65,
        );
        final Offset e = Offset(
          forearmEnd - handLen * lenFrac,
          midY + maxHalfH * (i == 0 ? -0.56 : yFrac * 0.92),
        );
        canvas.drawLine(s, e, fingerOutline);
        canvas.drawLine(s, e, fingerBone);
      }
    }
  }

  /// Natural standing bilateral upper-limb diagram with sloped trapezius/deltoids,
  /// paired S-curved clavicles, carrying-angle arms, intact sound hand (and
  /// intact affected hand for orthotics), and osteological humerus/ulna/radius.
  static void drawNaturalUpperLimbAnatomy(
    Canvas canvas, {
    required Size size,
    required bool isLeftAffected,
    required bool isAffectedIntact,
    required bool isDark,
    required double shoulderY,
    required double elbowY,
    required double wristY,
    required double distalAffectedY,
  }) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double neckHalfW = math.min(w * 0.045, 16.0);
    final double shoulderHalfW = math.min(w * 0.17, 62.0);
    final double waistHalfW = shoulderHalfW * 0.68;
    final double hipHalfW = shoulderHalfW * 0.80;

    // 1. Head & neck softly grounded above sloped trapezius
    final Path head =
        Path()..addOval(
          Rect.fromCenter(
            center: Offset(cx, h * 0.105),
            width: math.min(w * 0.10, 34.0),
            height: h * 0.125,
          ),
        );
    NaturalBoneRenderer.drawSculptedTissue(
      canvas,
      head,
      bounds: head.getBounds(),
      isDark: isDark,
      vertical: true,
      isGhost: true,
    );

    // 2. Anatomical head-neck-trapezius-ribcage-waist-hip contour
    final Path torso =
        Path()
          ..moveTo(cx - neckHalfW, h * 0.155)
          ..lineTo(cx - neckHalfW, h * 0.195)
          ..quadraticBezierTo(
            cx - shoulderHalfW * 0.72,
            shoulderY - h * 0.035,
            cx - shoulderHalfW,
            shoulderY + h * 0.015,
          )
          ..cubicTo(
            cx - shoulderHalfW * 0.94,
            shoulderY + h * 0.18,
            cx - waistHalfW,
            h * 0.46,
            cx - waistHalfW * 1.04,
            h * 0.56,
          )
          ..quadraticBezierTo(
            cx - hipHalfW,
            h * 0.67,
            cx - hipHalfW * 0.78,
            h * 0.73,
          )
          ..quadraticBezierTo(cx, h * 0.75, cx + hipHalfW * 0.78, h * 0.73)
          ..quadraticBezierTo(
            cx + hipHalfW,
            h * 0.67,
            cx + waistHalfW * 1.04,
            h * 0.56,
          )
          ..cubicTo(
            cx + waistHalfW,
            h * 0.46,
            cx + shoulderHalfW * 0.94,
            shoulderY + h * 0.18,
            cx + shoulderHalfW,
            shoulderY + h * 0.015,
          )
          ..quadraticBezierTo(
            cx + shoulderHalfW * 0.72,
            shoulderY - h * 0.035,
            cx + neckHalfW,
            h * 0.195,
          )
          ..lineTo(cx + neckHalfW, h * 0.155)
          ..close();
    NaturalBoneRenderer.drawSculptedTissue(
      canvas,
      torso,
      bounds: torso.getBounds(),
      isDark: isDark,
      vertical: true,
      isGhost: true,
    );

    // Paired S-curved clavicles + sternal manubrium
    final Path sternum =
        Path()
          ..moveTo(cx - 5, shoulderY - 3)
          ..lineTo(cx + 5, shoulderY - 3)
          ..lineTo(cx + 3, shoulderY + h * 0.075)
          ..quadraticBezierTo(
            cx,
            shoulderY + h * 0.09,
            cx - 3,
            shoulderY + h * 0.075,
          )
          ..close();
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      sternum,
      bounds: sternum.getBounds(),
      isDark: isDark,
      opacity: 0.55,
      strokeWidth: 0.85,
    );
    final Paint clavFill =
        Paint()
          ..color = (isDark ? const Color(0xFFDCD0BA) : const Color(0xFFE7DCCA))
              .withValues(alpha: 0.82)
          ..strokeWidth = 3.8
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
    final Paint clavOutline =
        Paint()
          ..color = (isDark ? const Color(0xFF7D6F5B) : const Color(0xFF786955))
              .withValues(alpha: 0.75)
          ..strokeWidth = 5.2
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
    for (final double s in <double>[-1.0, 1.0]) {
      final Path c =
          Path()
            ..moveTo(cx + s * 4, shoulderY - 1)
            ..cubicTo(
              cx + s * shoulderHalfW * 0.36,
              shoulderY - 8,
              cx + s * shoulderHalfW * 0.68,
              shoulderY + 4,
              cx + s * shoulderHalfW * 0.96,
              shoulderY - 2,
            );
      canvas.drawPath(c, clavOutline);
      canvas.drawPath(c, clavFill);
    }

    void drawArm({
      required bool isLeftSide,
      required bool isAffected,
      required bool intact,
    }) {
      final double s = isLeftSide ? -1.0 : 1.0;
      final double shX = cx + s * (shoulderHalfW * 0.95);
      final double elX = cx + s * (shoulderHalfW * 1.12);
      final double wrX = cx + s * (shoulderHalfW * 1.28);
      final double endY = intact ? wristY : distalAffectedY;
      final double endX =
          intact
              ? wrX
              : (elX +
                  (wrX - elX) *
                      ((distalAffectedY - elbowY) /
                              math.max(1.0, wristY - elbowY))
                          .clamp(0.0, 1.0));

      // Organic deltoid -> biceps -> elbow -> brachioradialis -> wrist contour
      final Path armPath = Path();
      armPath.moveTo(shX - s * 7, shoulderY - 8);
      armPath.cubicTo(
        shX + s * 15,
        shoulderY - 8,
        shX + s * 19,
        shoulderY + 14,
        elX + s * 11,
        elbowY - 8,
      );
      if (intact) {
        armPath.cubicTo(
          elX + s * 13,
          elbowY + 16,
          wrX + s * 7,
          wristY - 16,
          wrX + s * 5,
          wristY,
        );
        // Sculpted intact hand: thumb + rounded palm + 4 finger tips
        armPath.quadraticBezierTo(
          wrX + s * 10,
          wristY + 11,
          wrX + s * 13,
          wristY + 20,
        );
        armPath.quadraticBezierTo(
          wrX + s * 9,
          wristY + 26,
          wrX + s * 4,
          wristY + 34,
        );
        armPath.quadraticBezierTo(
          wrX - s * 3,
          wristY + 38,
          wrX - s * 7,
          wristY + 24,
        );
        armPath.lineTo(wrX - s * 5, wristY);
        armPath.cubicTo(
          wrX - s * 7,
          wristY - 18,
          elX - s * 10,
          elbowY + 12,
          elX - s * 9,
          elbowY - 4,
        );
      } else {
        // Tapered rounded residual limb
        armPath.quadraticBezierTo(
          endX + s * 10,
          endY - 10,
          endX + s * 8,
          endY - 2,
        );
        armPath.quadraticBezierTo(endX, endY + 12, endX - s * 8, endY - 2);
        armPath.quadraticBezierTo(
          elX - s * 10,
          elbowY + 14,
          elX - s * 9,
          elbowY - 4,
        );
      }
      armPath.cubicTo(
        shX - s * 10,
        shoulderY + 26,
        shX - s * 8,
        shoulderY + 8,
        shX - s * 7,
        shoulderY - 8,
      );
      armPath.close();

      NaturalBoneRenderer.drawSculptedTissue(
        canvas,
        armPath,
        bounds: armPath.getBounds(),
        isDark: isDark,
        vertical: true,
        isGhost: !isAffected,
      );

      final double boneOpacity = isAffected ? 0.96 : 0.34;

      // Sculpted curved humerus (spherical head + flared epicondyles)
      final Path hum =
          Path()
            ..moveTo(shX - s * 2, shoulderY + 1)
            ..cubicTo(
              shX + s * 7,
              shoulderY - 6,
              shX + s * 8,
              shoulderY + 6,
              shX + s * 4,
              shoulderY + 10,
            )
            ..quadraticBezierTo(
              (shX + elX) / 2 + s * 3,
              (shoulderY + elbowY) / 2,
              elX + s * 6,
              elbowY - 3,
            )
            ..quadraticBezierTo(elX, elbowY + 5, elX - s * 6, elbowY - 3)
            ..quadraticBezierTo(
              (shX + elX) / 2 - s * 3,
              (shoulderY + elbowY) / 2,
              shX - s * 3,
              shoulderY + 10,
            )
            ..close();
      NaturalBoneRenderer.drawNaturalBone(
        canvas,
        hum,
        bounds: hum.getBounds(),
        isDark: isDark,
        opacity: boneOpacity,
        strokeWidth: 0.95,
      );

      // Natural bowed radius & ulna
      final double ulnaEndY = endY - (intact ? 2 : 5);
      final Path ulna =
          Path()
            ..moveTo(elX - s * 4.5, elbowY + 3)
            ..quadraticBezierTo(
              (elX + endX) / 2 - s * 5,
              (elbowY + ulnaEndY) / 2,
              endX - s * 3.5,
              ulnaEndY,
            )
            ..lineTo(endX - s * 0.8, ulnaEndY)
            ..quadraticBezierTo(
              (elX + endX) / 2 - s * 1.5,
              (elbowY + ulnaEndY) / 2,
              elX - s * 1.0,
              elbowY + 3,
            )
            ..close();
      final Path rad =
          Path()
            ..moveTo(elX + s * 1.2, elbowY + 4)
            ..quadraticBezierTo(
              (elX + endX) / 2 + s * 5.2,
              (elbowY + ulnaEndY) / 2,
              endX + s * 3.8,
              ulnaEndY - 1,
            )
            ..lineTo(endX + s * 1.0, ulnaEndY - 1)
            ..quadraticBezierTo(
              (elX + endX) / 2 + s * 2.0,
              (elbowY + ulnaEndY) / 2,
              elX + s * 4.5,
              elbowY + 4,
            )
            ..close();
      NaturalBoneRenderer.drawNaturalBone(
        canvas,
        ulna,
        bounds: ulna.getBounds(),
        isDark: isDark,
        opacity: boneOpacity,
        strokeWidth: 0.85,
      );
      NaturalBoneRenderer.drawNaturalBone(
        canvas,
        rad,
        bounds: rad.getBounds(),
        isDark: isDark,
        opacity: boneOpacity,
        strokeWidth: 0.85,
      );

      // Hand bone hints for intact hands
      if (intact) {
        final Paint handRay =
            Paint()
              ..color = (isDark
                      ? const Color(0xFFE3D8C3)
                      : const Color(0xFF9C8B72))
                  .withValues(alpha: 0.72 * boneOpacity)
              ..strokeWidth = 1.4
              ..strokeCap = StrokeCap.round;
        for (int f = 0; f < 4; f++) {
          final double dx = -4.0 + f * 2.7;
          final double fLen = f == 1 ? 26.0 : (f == 3 ? 19.0 : 23.0);
          canvas.drawLine(
            Offset(wrX + s * dx, wristY + 4),
            Offset(wrX + s * (dx + 0.8), wristY + fLen),
            handRay,
          );
        }
        canvas.drawLine(
          Offset(wrX + s * 3, wristY + 6),
          Offset(wrX + s * 10, wristY + 18),
          handRay,
        );
      }
    }

    drawArm(isLeftSide: !isLeftAffected, isAffected: false, intact: true);
    drawArm(
      isLeftSide: isLeftAffected,
      isAffected: true,
      intact: isAffectedIntact,
    );
  }

  /// Medical-atlas **Transverse (Axial) Plane** trunk cross-section used for
  /// spinal orthoses (TLSO/LSO/Boston/scoliosis braces).
  ///
  /// Displays Anterior (top), Posterior (bottom), Right (left), Left (right),
  /// sculpted body wall, axial vertebra with spinal canal + spinous/transverse
  /// processes, ribs/iliac crests, AP/ML caliper lines, and outer circumference.
  static void drawTransverseTrunkSection(
    Canvas canvas, {
    required Size size,
    required bool hasRibs,
    required bool isPelvic,
    required String levelLabel,
    required bool isDark,
    required int? activeMetric, // 0=Circ, 1=ML, 2=AP
    bool showScoliosisVectors = true,
  }) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double cy = h / 2 + 4;
    final double rx = math.min(w * 0.31, 128.0);
    final double ry = math.min(h * 0.28, 72.0);
    final Color accent =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color subtleInk =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    // 1. Soft axial cross-section trunk outline (wider laterally, flattened posteriorly)
    final Path bodyWall =
        Path()
          ..moveTo(cx, cy - ry)
          ..cubicTo(
            cx + rx * 0.78,
            cy - ry * 0.96,
            cx + rx,
            cy - ry * 0.36,
            cx + rx,
            cy + ry * 0.08,
          )
          ..cubicTo(
            cx + rx * 0.98,
            cy + ry * 0.68,
            cx + rx * 0.56,
            cy + ry * 1.02,
            cx,
            cy + ry * 0.92,
          )
          ..cubicTo(
            cx - rx * 0.56,
            cy + ry * 1.02,
            cx - rx * 0.98,
            cy + ry * 0.68,
            cx - rx,
            cy + ry * 0.08,
          )
          ..cubicTo(
            cx - rx,
            cy - ry * 0.36,
            cx - rx * 0.78,
            cy - ry * 0.96,
            cx,
            cy - ry,
          )
          ..close();

    NaturalBoneRenderer.drawSculptedTissue(
      canvas,
      bodyWall,
      bounds: bodyWall.getBounds(),
      isDark: isDark,
      vertical: false,
    );

    // 2. Curved axial rib arcs (Chest/Xiphoid) or iliac crests (Pelvis)
    if (hasRibs) {
      final Paint ribFill =
          Paint()
            ..color = (isDark
                    ? const Color(0xFFDCD0BA)
                    : const Color(0xFFE7DCCA))
                .withValues(alpha: 0.78)
            ..strokeWidth = 5.2
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke;
      final Paint ribBorder =
          Paint()
            ..color = (isDark
                    ? const Color(0xFF7D6F5B)
                    : const Color(0xFF786955))
                .withValues(alpha: 0.85)
            ..strokeWidth = 6.8
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke;
      for (final double s in <double>[-1.0, 1.0]) {
        final Path rib =
            Path()
              ..moveTo(cx + s * rx * 0.14, cy + ry * 0.52)
              ..cubicTo(
                cx + s * rx * 0.84,
                cy + ry * 0.68,
                cx + s * rx * 0.90,
                cy - ry * 0.66,
                cx + s * rx * 0.12,
                cy - ry * 0.74,
              );
        canvas.drawPath(rib, ribBorder);
        canvas.drawPath(rib, ribFill);
      }
      // Sternum cross-section anteriorly
      final RRect sternum = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy - ry * 0.78),
          width: rx * 0.24,
          height: ry * 0.14,
        ),
        const Radius.circular(4),
      );
      NaturalBoneRenderer.drawNaturalBone(
        canvas,
        Path()..addRRect(sternum),
        bounds: sternum.outerRect,
        isDark: isDark,
        vertical: false,
      );
    } else if (isPelvic) {
      for (final double s in <double>[-1.0, 1.0]) {
        final Path wing =
            Path()
              ..moveTo(cx + s * rx * 0.18, cy + ry * 0.42)
              ..cubicTo(
                cx + s * rx * 0.72,
                cy + ry * 0.58,
                cx + s * rx * 0.88,
                cy - ry * 0.10,
                cx + s * rx * 0.70,
                cy - ry * 0.48,
              )
              ..quadraticBezierTo(
                cx + s * rx * 0.60,
                cy - ry * 0.34,
                cx + s * rx * 0.58,
                cy - ry * 0.04,
              )
              ..quadraticBezierTo(
                cx + s * rx * 0.54,
                cy + ry * 0.30,
                cx + s * rx * 0.16,
                cy + ry * 0.26,
              )
              ..close();
        NaturalBoneRenderer.drawNaturalBone(
          canvas,
          wing,
          bounds: wing.getBounds(),
          isDark: isDark,
          vertical: false,
        );
      }
    }

    // 3. Axial vertebra body + spinal canal + transverse & spinous processes (posterior)
    final double vY = cy + ry * 0.46;
    final double vr = math.min(rx * 0.17, 22.0);
    final Path vert =
        Path()
          // Kidney-shaped vertebral body
          ..addOval(
            Rect.fromCenter(
              center: Offset(cx, vY - vr * 0.38),
              width: vr * 1.9,
              height: vr * 1.35,
            ),
          )
          // Transverse processes
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(cx, vY + vr * 0.24),
                width: vr * 2.8,
                height: vr * 0.48,
              ),
              const Radius.circular(4),
            ),
          )
          // Posterior spinous process
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(cx, vY + vr * 0.92),
                width: vr * 0.48,
                height: vr * 1.15,
              ),
              const Radius.circular(3),
            ),
          );
    NaturalBoneRenderer.drawNaturalBone(
      canvas,
      vert,
      bounds: vert.getBounds(),
      isDark: isDark,
      vertical: false,
    );
    // Spinal canal cavity
    canvas.drawCircle(
      Offset(cx, vY + vr * 0.28),
      vr * 0.28,
      Paint()
        ..color = isDark ? const Color(0xFF0F1722) : const Color(0xFFE2E8F0),
    );

    // 4. Optional subtle 3-point scoliosis derotation / rib-hump pressure vectors
    if (showScoliosisVectors) {
      final Paint vecPaint =
          Paint()
            ..color = const Color(0xFFD97706).withValues(alpha: 0.85)
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round;
      // Right posterolateral rib-hump derotation push arrow
      final Offset aStart = Offset(cx + rx * 1.10, cy + ry * 0.46);
      final Offset aEnd = Offset(cx + rx * 0.78, cy + ry * 0.28);
      canvas.drawLine(aStart, aEnd, vecPaint);
      canvas.drawLine(aEnd, aEnd.translate(7, -1), vecPaint);
      canvas.drawLine(aEnd, aEnd.translate(3, 7), vecPaint);
    }

    // 5. Outer Circumference highlight ring (metric 0)
    final bool circActive = activeMetric == 0;
    canvas.drawPath(
      bodyWall,
      Paint()
        ..color = circActive ? accent : accent.withValues(alpha: 0.45)
        ..strokeWidth = circActive ? 3.2 : 1.6
        ..style = PaintingStyle.stroke,
    );

    // 6. ML caliper width line (metric 1)
    final bool mlActive = activeMetric == 1;
    final Paint mlPaint =
        Paint()
          ..color = mlActive ? accent : subtleInk.withValues(alpha: 0.85)
          ..strokeWidth = mlActive ? 2.6 : 1.4;
    canvas.drawLine(Offset(cx - rx - 8, cy), Offset(cx + rx + 8, cy), mlPaint);
    canvas.drawLine(
      Offset(cx - rx - 8, cy - 10),
      Offset(cx - rx - 8, cy + 10),
      mlPaint,
    );
    canvas.drawLine(
      Offset(cx + rx + 8, cy - 10),
      Offset(cx + rx + 8, cy + 10),
      mlPaint,
    );

    // 7. AP caliper depth line (metric 2)
    final bool apActive = activeMetric == 2;
    final Paint apPaint =
        Paint()
          ..color = apActive ? accent : subtleInk.withValues(alpha: 0.85)
          ..strokeWidth = apActive ? 2.6 : 1.4;
    canvas.drawLine(Offset(cx, cy - ry - 8), Offset(cx, cy + ry + 8), apPaint);
    canvas.drawLine(
      Offset(cx - 10, cy - ry - 8),
      Offset(cx + 10, cy - ry - 8),
      apPaint,
    );
    canvas.drawLine(
      Offset(cx - 10, cy + ry + 8),
      Offset(cx + 10, cy + ry + 8),
      apPaint,
    );

    // 8. Anatomical orientation labels (Anterior, Posterior, Right, Left)
    void paintTag(Offset pos, String text, {Color? color, bool bold = false}) {
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: color ?? subtleInk,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }

    paintTag(
      Offset(cx, 12),
      'Anterior  •  $levelLabel',
      color: accent,
      bold: true,
    );
    paintTag(Offset(cx, h - 12), 'Posterior (Spinous)');
    paintTag(Offset(20, cy), 'R');
    paintTag(Offset(w - 20, cy), 'L');
    paintTag(
      Offset(cx + rx * 0.45, cy - 10),
      'ML',
      color: mlActive ? accent : subtleInk,
      bold: mlActive,
    );
    paintTag(
      Offset(cx + 16, cy - ry * 0.42),
      'AP',
      color: apActive ? accent : subtleInk,
      bold: apActive,
    );
  }

  /// Standing coronal trunk & spine with dynamic **Cobb angle** end-vertebra
  /// tangent lines responding live to [primaryCobbDeg].
  static void drawCoronalScoliosisSpine(
    Canvas canvas, {
    required Size size,
    required bool isDark,
    double? primaryCobbDeg,
  }) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double topY = h * 0.14;
    final double iliacY = h * 0.68;
    final double shoulderHalfW = math.min(w * 0.19, 76.0);

    final Path torso = buildNaturalTorsoContour(
      centerX: cx,
      topY: topY,
      bottomY: h * 0.82,
      shoulderHalfW: shoulderHalfW,
    );
    NaturalBoneRenderer.drawSculptedTissue(
      canvas,
      torso,
      bounds: torso.getBounds(),
      isDark: isDark,
      vertical: true,
    );

    // Paired ribcage arcs
    final Paint ribPaint =
        Paint()
          ..color = (isDark ? const Color(0xFFD8CCB8) : const Color(0xFF7E705D))
              .withValues(alpha: 0.42)
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
    for (int i = 0; i < 6; i++) {
      final double ry = h * (0.26 + i * 0.052);
      final double rw = math.min(w * (0.27 - i * 0.012), 108.0);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, ry), width: rw, height: 18),
        0,
        math.pi,
        false,
        ribPaint,
      );
    }

    // Natural pelvis at base
    drawNaturalPelvis(
      canvas,
      center: Offset(cx, iliacY + h * 0.04),
      width: math.min(w * 0.30, 120.0),
      height: h * 0.16,
      isDark: isDark,
      opacity: 0.86,
    );

    // Lateral scoliosis curve magnitude driven by entered Primary Cobb angle (°)
    final double deg = (primaryCobbDeg ?? 18.0).clamp(0.0, 90.0);
    final double curveAmp = (deg / 45.0) * math.min(w * 0.085, 30.0);

    final List<Offset> centers = <Offset>[];
    const int count = 11;
    for (int i = 0; i < count; i++) {
      final double t = i / (count - 1);
      final double y = h * (0.18 + t * 0.48);
      final double x = cx + math.sin(t * math.pi * 1.15) * curveAmp;
      centers.add(Offset(x, y));
      drawNaturalVertebra(
        canvas,
        center: Offset(x, y),
        width: math.min(w * 0.055, 20.0),
        height: h * 0.036,
        isDark: isDark,
      );
    }

    // Draw Cobb angle end-vertebra tangent lines & degree badge
    final Color cobbColor =
        isDark ? const Color(0xFFFFB74D) : const Color(0xFFB45309);
    final Paint cobbPaint =
        Paint()
          ..color = cobbColor
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;

    final Offset sup = centers[1];
    final Offset inf = centers[7];
    final double tilt = (deg * math.pi / 180.0) * 0.32;
    canvas.drawLine(
      sup.translate(-34 * math.cos(tilt), -34 * math.sin(tilt)),
      sup.translate(46 * math.cos(tilt), 46 * math.sin(tilt)),
      cobbPaint,
    );
    canvas.drawLine(
      inf.translate(-34 * math.cos(-tilt), -34 * math.sin(-tilt)),
      inf.translate(46 * math.cos(-tilt), 46 * math.sin(-tilt)),
      cobbPaint,
    );

    final String cobbText =
        primaryCobbDeg == null
            ? 'Cobb°'
            : '${primaryCobbDeg.toStringAsFixed(0)}°';
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: cobbText,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: cobbColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx + curveAmp + 22, (sup.dy + inf.dy) / 2 - 7));
  }
}

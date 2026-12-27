import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:po_clinical_studio/shared/themes/app_colors.dart';
import 'package:po_clinical_studio/shared/themes/app_theme.dart';

double _relativeLuminance(Color c) {
  double channel(double v) {
    return v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrastRatio(Color a, Color b) {
  final double la = _relativeLuminance(a);
  final double lb = _relativeLuminance(b);
  final double lighter = math.max(la, lb);
  final double darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('AppColors & AppTheme WCAG AA contrast (>= 4.5:1)', () {
    test('light theme text and primary controls meet AA contrast', () {
      final ColorScheme scheme = AppTheme.light.colorScheme;
      expect(
        _contrastRatio(AppColors.lightTextPrimary, AppColors.lightCanvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.lightTextPrimary, AppColors.lightSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.lightTextSecondary, AppColors.lightCanvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.lightTextSecondary, AppColors.lightSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.onError, scheme.error),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('dark theme text and primary controls meet AA contrast', () {
      final ColorScheme scheme = AppTheme.dark.colorScheme;
      expect(
        _contrastRatio(AppColors.darkTextPrimary, AppColors.darkCanvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.darkTextPrimary, AppColors.darkSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.darkTextPrimary, AppColors.darkSurfaceAlt),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.darkTextSecondary, AppColors.darkCanvas),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.darkTextSecondary, AppColors.darkSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.darkTextSecondary, AppColors.darkSurfaceAlt),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.onError, scheme.error),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('semantic colors meet AA contrast on light and dark surfaces', () {
      for (final Color c in <Color>[
        AppColors.dangerFor(Brightness.light),
        AppColors.warningFor(Brightness.light),
        AppColors.successFor(Brightness.light),
        AppColors.infoFor(Brightness.light),
      ]) {
        expect(
          _contrastRatio(c, AppColors.lightSurface),
          greaterThanOrEqualTo(4.5),
          reason: 'Light semantic color $c must reach 4.5:1 on lightSurface',
        );
      }

      for (final Color c in <Color>[
        AppColors.dangerFor(Brightness.dark),
        AppColors.warningFor(Brightness.dark),
        AppColors.successFor(Brightness.dark),
        AppColors.infoFor(Brightness.dark),
      ]) {
        expect(
          _contrastRatio(c, AppColors.darkSurface),
          greaterThanOrEqualTo(4.5),
          reason: 'Dark semantic color $c must reach 4.5:1 on darkSurface',
        );
        expect(
          _contrastRatio(c, AppColors.darkCanvas),
          greaterThanOrEqualTo(4.5),
          reason: 'Dark semantic color $c must reach 4.5:1 on darkCanvas',
        );
      }
    });
  });
}

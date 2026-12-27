import 'package:material_ui/material_ui.dart';

/// Precision clinical color palette: Crisp Alabaster & Surgical Teal for
/// daylight clinics, paired with Obsidian Slate & Luminous Teal for dark
/// workshops. All foreground/surface pairs meet WCAG AA (>= 4.5:1) contrast.
class AppColors {
  AppColors._();

  // Light theme base & surfaces (crisp alabaster / pure white)
  static const Color lightCanvas = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEDF2F7);
  static const Color lightBorder = Color(0xFFD6E0EA);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  // Dark theme base & surfaces (clean obsidian slate)
  static const Color darkCanvas = Color(0xFF0B1118);
  static const Color darkSurface = Color(0xFF131C26);
  static const Color darkSurfaceAlt = Color(0xFF1C2836);
  static const Color darkBorder = Color(0xFF28384A);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Brand surgical teal & clinical slate-blue accents
  static const Color primaryLight = Color(0xFF0D6E6E); // Deep surgical teal
  static const Color primaryDark = Color(0xFF2DD4BF); // Luminous surgical teal
  static const Color secondaryLight = Color(0xFF1E5F8A); // Clinical steel blue
  static const Color secondaryDark = Color(0xFF60A5FA); // Crisp sky blue

  // Semantic clinical states (light surfaces)
  static const Color statusSuccess = Color(0xFF0F766E);
  static const Color statusWarning = Color(0xFFB45309);
  static const Color statusDanger = Color(0xFFDC2626);
  static const Color statusInfo = Color(0xFF1D4ED8);

  // Semantic clinical states (dark surfaces — high-contrast AA variants)
  static const Color statusSuccessDark = Color(0xFF34D399);
  static const Color statusWarningDark = Color(0xFFFBBF24);
  static const Color statusDangerDark = Color(0xFFF87171);
  static const Color statusInfoDark = Color(0xFF60A5FA);

  static Color successFor(Brightness brightness) =>
      brightness == Brightness.dark ? statusSuccessDark : statusSuccess;

  static Color warningFor(Brightness brightness) =>
      brightness == Brightness.dark ? statusWarningDark : statusWarning;

  static Color dangerFor(Brightness brightness) =>
      brightness == Brightness.dark ? statusDangerDark : statusDanger;

  static Color infoFor(Brightness brightness) =>
      brightness == Brightness.dark ? statusInfoDark : statusInfo;
}

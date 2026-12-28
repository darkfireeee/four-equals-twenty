import 'package:material_ui/material_ui.dart';

class AppPalette {
  final Brightness brightness;
  final Color bg;
  final Color surface;
  final Color surfaceElevated;
  final Color cardGradStart;
  final Color cardGradEnd;
  final Color tileBg;
  final Color tileBorder;
  final Color tileSelectedBg;
  final Color slotBg;
  final Color slotBorder;
  final Color slotActiveBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color success;
  final Color error;
  final Color warning;
  final Color disabledFg;
  final Color disabledBg;

  const AppPalette({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surfaceElevated,
    required this.cardGradStart,
    required this.cardGradEnd,
    required this.tileBg,
    required this.tileBorder,
    required this.tileSelectedBg,
    required this.slotBg,
    required this.slotBorder,
    required this.slotActiveBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.success,
    required this.error,
    required this.warning,
    required this.disabledFg,
    required this.disabledBg,
  });

  /// Faithful to the dark midnight-navy minimalist aesthetic of 4=10 (from reference screenshot).
  static const AppPalette dark = AppPalette(
    brightness: Brightness.dark,
    bg: Color(0xFF050914),
    surface: Color(0xFF0D1424),
    surfaceElevated: Color(0xFF151E32),
    cardGradStart: Color(0xFF0C1220),
    cardGradEnd: Color(0xFF474E5A),
    tileBg: Color(0xFF101829),
    tileBorder: Color(0xFF2B364E),
    tileSelectedBg: Color(0xFF1C2B48),
    slotBg: Color(0xFF0A101E),
    slotBorder: Color(0xFF2B364E),
    slotActiveBorder: Color(0xFFE8EFF8),
    textPrimary: Color(0xFFF0F4FA),
    textSecondary: Color(0xFF9AA5B8),
    textMuted: Color(0xFF5D677A),
    accent: Color(0xFF7CB8FF),
    success: Color(0xFF4ADE80),
    error: Color(0xFFF87171),
    warning: Color(0xFFFBBF24),
    disabledFg: Color(0xFF333D52),
    disabledBg: Color(0xFF090E1A),
  );

  /// Serene warm-paper light theme option.
  static const AppPalette light = AppPalette(
    brightness: Brightness.light,
    bg: Color(0xFFF6F5F0),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFECEAE2),
    cardGradStart: Color(0xFFFFFFFF),
    cardGradEnd: Color(0xFFE2DFD4),
    tileBg: Color(0xFFFFFFFF),
    tileBorder: Color(0xFFD5D1C5),
    tileSelectedBg: Color(0xFFE6EDF8),
    slotBg: Color(0xFFEFEDE6),
    slotBorder: Color(0xFFC9C4B6),
    slotActiveBorder: Color(0xFF152036),
    textPrimary: Color(0xFF121826),
    textSecondary: Color(0xFF596274),
    textMuted: Color(0xFF8C94A4),
    accent: Color(0xFF2563EB),
    success: Color(0xFF16A34A),
    error: Color(0xFFDC2626),
    warning: Color(0xFFD97706),
    disabledFg: Color(0xFFC2BDB0),
    disabledBg: Color(0xFFECEAE3),
  );
}

ThemeData buildAppTheme(AppPalette p) {
  return ThemeData(
    brightness: p.brightness,
    scaffoldBackgroundColor: p.bg,
    fontFamily: 'JetBrainsMono',
    colorScheme: ColorScheme(
      brightness: p.brightness,
      primary: p.textPrimary,
      onPrimary: p.bg,
      secondary: p.accent,
      onSecondary: p.bg,
      error: p.error,
      onError: Colors.white,
      surface: p.surface,
      onSurface: p.textPrimary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    useMaterial3: true,
  );
}

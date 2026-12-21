import 'package:material_ui/material_ui.dart';

/// Deep oceanic engineering lab visual system — high contrast, crisp aquatic tones.
class AppTheme {
  AppTheme._();

  static const Color abyssBg = Color(0xFF041019);
  static const Color panelSurface = Color(0xFF0A1D2C);
  static const Color cardSurface = Color(0xFF0F283A);
  static const Color cardElevated = Color(0xFF143349);
  static const Color subtleBorder = Color(0xFF1F425B);

  static const Color aquaPrimary = Color(0xFF22D3EE);
  static const Color skyAccent = Color(0xFF38BDF8);
  static const Color emeraldEnergy = Color(0xFF34D399);
  static const Color amberPower = Color(0xFFF59E0B);
  static const Color coralHeat = Color(0xFFFB7185);

  static const Color textPrimary = Color(0xFFF0F9FF);
  static const Color textSecondary = Color(0xFF94B4C9);
  static const Color textMuted = Color(0xFF648399);

  static ThemeData darkOceanic() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: abyssBg,
      colorScheme: const ColorScheme.dark(
        primary: aquaPrimary,
        onPrimary: Color(0xFF031824),
        secondary: emeraldEnergy,
        onSecondary: Color(0xFF031A14),
        tertiary: amberPower,
        surface: panelSurface,
        onSurface: textPrimary,
        outline: subtleBorder,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: subtleBorder, width: 1),
        ),
      ),
      dividerColor: subtleBorder,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardElevated,
        contentTextStyle: const TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

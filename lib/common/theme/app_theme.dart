import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../resources/colors.dart';

abstract final class AppTheme {
  static ThemeData theme(final BuildContext context) => _build(Brightness.light);

  static ThemeData darkTheme(final BuildContext context) => _build(Brightness.dark);

  static ThemeData _build(final Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final Color background = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final Color surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final Color card = isDark ? AppColors.darkCard : AppColors.lightCard;
    final Color text = isDark ? AppColors.darkText : AppColors.lightText;
    final TextTheme baseTextTheme = ThemeData(brightness: brightness).textTheme;

    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      error: AppColors.error,
      surface: surface,
      onSurface: text,
      surfaceContainerHighest: card,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: GoogleFonts.poppinsTextTheme(baseTextTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: text,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

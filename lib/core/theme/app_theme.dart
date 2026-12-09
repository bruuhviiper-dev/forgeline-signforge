import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark()  => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final seed   = isDark ? AppColors.forgePurpleDarkMode : AppColors.forgePurple;

    final cs = ColorScheme.fromSeed(
      seedColor:        seed,
      brightness:       brightness,
      primary:          seed,
      primaryContainer: isDark ? AppColors.forgePurpleDark : AppColors.forgePurpleLight,
    );

    final base = isDark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);

    return base.copyWith(
      colorScheme: cs,
      scaffoldBackgroundColor: isDark ? AppColors.ink : AppColors.surfaceLight,
      cardColor: isDark ? AppColors.surfaceDark : Colors.white,
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor:    isDark ? Colors.white : AppColors.ink,
        displayColor: isDark ? Colors.white : AppColors.ink,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor:  isDark ? AppColors.ink : Colors.white,
        foregroundColor:  isDark ? Colors.white  : AppColors.ink,
        elevation:        0,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        indicatorColor:  cs.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => GoogleFonts.inter(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color:     isDark ? AppColors.surfaceDark : const Color(0xFFE2E8F0),
        thickness: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: seed,
          foregroundColor: Colors.white,
          shape:     RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding:   const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
    );
  }
}

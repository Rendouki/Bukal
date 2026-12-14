import 'package:flutter/material.dart';

/// Colour palette for Bukal. Each of the three pillars of the app
/// (self-love, elders, life) has an accent, a dark text colour and a soft
/// background so screens stay consistent and readable.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFA8456B); // plum-rose
  static const Color background = Color(0xFFFFF8F1); // warm cream
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF3B2A2F);
  static const Color textMuted = Color(0xFF6E5C61);
  static const Color outline = Color(0xFFE6D9D0);

  // Pillar 1: self-love (rose)
  static const Color selfAccent = Color(0xFFD96C8C);
  static const Color selfDark = Color(0xFFA8456B);
  static const Color selfSoft = Color(0xFFFCE4EA);

  // Pillar 2: respect for elders (amber)
  static const Color eldersAccent = Color(0xFFE0A030);
  static const Color eldersDark = Color(0xFF8A5A00);
  static const Color eldersSoft = Color(0xFFFFF0CC);

  // Pillar 3: appreciating life (sage green)
  static const Color lifeAccent = Color(0xFF5BAA82);
  static const Color lifeDark = Color(0xFF2B6B4A);
  static const Color lifeSoft = Color(0xFFDFF3E6);
}

ThemeData buildAppTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.textDark,
  );

  final RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textDark,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.selfSoft,
      height: 68,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: buttonShape,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: buttonShape,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// Shared text-field look used by every form in the app.
InputDecoration fieldDecoration(
  String label, {
  String? hint,
  IconData? icon,
}) {
  final OutlineInputBorder normal = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AppColors.outline),
  );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon),
    filled: true,
    fillColor: Colors.white,
    border: normal,
    enabledBorder: normal,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
  );
}

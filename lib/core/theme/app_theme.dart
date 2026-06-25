import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color cream = Color(0xFFFDFBF7);
  static const Color terracotta = Color(0xFFCB785C);
  static const Color sage = Color(0xFF8BA888);
  static const Color sunsetStart = Color(0xFFF6B89A);
  static const Color sunsetEnd = Color(0xFFE98A7D);
  static const Color textDark = Color(0xFF3A332E);

  // Gradiente dei pulsanti primari (CTA) — arancio → rosso, come nel prototipo.
  static const Color ctaStart = Color(0xFFF7951E);
  static const Color ctaEnd = Color(0xFFEF4D5E);

  /// Gradiente standard dei pulsanti primari.
  static const LinearGradient ctaGradient = LinearGradient(
    colors: [ctaStart, ctaEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.terracotta,
    primary: AppColors.terracotta,
    secondary: AppColors.sage,
    surface: AppColors.cream,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.cream,
    textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Poppins',
          bodyColor: AppColors.textDark,
          displayColor: AppColors.textDark,
        ),
  );
}

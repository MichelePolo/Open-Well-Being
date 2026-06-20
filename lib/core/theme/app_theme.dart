import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color cream = Color(0xFFFDFBF7);
  static const Color terracotta = Color(0xFFCB785C);
  static const Color sage = Color(0xFF8BA888);
  static const Color sunsetStart = Color(0xFFF6B89A);
  static const Color sunsetEnd = Color(0xFFE98A7D);
  static const Color textDark = Color(0xFF3A332E);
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
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.cream,
    textTheme: ThemeData.light().textTheme.apply(
          bodyColor: AppColors.textDark,
          displayColor: AppColors.textDark,
        ),
  );
}

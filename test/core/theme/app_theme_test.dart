import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/core/theme/app_theme.dart';

void main() {
  test('AppColors espone la palette del design system', () {
    expect(AppColors.cream, const Color(0xFFFDFBF7));
    expect(AppColors.terracotta, const Color(0xFFCB785C));
    expect(AppColors.sage, const Color(0xFF8BA888));
  });

  test('buildAppTheme usa lo sfondo crema ed è material3', () {
    final theme = buildAppTheme();
    expect(theme.scaffoldBackgroundColor, AppColors.cream);
    expect(theme.useMaterial3, true);
  });
}

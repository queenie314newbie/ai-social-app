import 'package:ai_social_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('light theme derives its primary colour from the seed', () {
    // Regression guard: with M3 defaults, `primarySwatch` no longer sets the
    // primary role, so the app fell back to the default purple.
    final ThemeData fallback = ThemeData();

    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.light.colorScheme.primary, isNot(fallback.colorScheme.primary));
  });

  test('dark theme is dark and does not reuse the light primary', () {
    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(
      AppTheme.dark.colorScheme.primary,
      isNot(AppTheme.light.colorScheme.primary),
    );
  });
}

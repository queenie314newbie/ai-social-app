import 'package:flutter/material.dart';

/// Brand seed colour for both palettes.
const Color kSeedColor = Colors.deepPurple;

/// Light and dark Material 3 themes derived from a single seed colour.
///
/// Uses [ColorScheme.fromSeed] because Material 3 is enabled by default and the
/// old `primarySwatch` argument no longer changes `colorScheme.primary` — the
/// app rendered in the default purple regardless of the brand colour.
class AppTheme {
  const AppTheme._();

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: kSeedColor,
        brightness: brightness,
      ),
    );
  }
}

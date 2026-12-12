import 'package:flutter/material.dart';

const kNavy = Color(0xFF0B1F3A);
const kGold = Color(0xFFD9A441);
const kSurface = Color(0xFF12294A);

// Uses the system font for now: runtime-downloaded fonts caused clipped
// Arabic text. A bundled Arabic font can be added later as an asset.
ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: kNavy,
    colorScheme: const ColorScheme.dark(primary: kGold, surface: kSurface),
    appBarTheme: const AppBarTheme(backgroundColor: kNavy, elevation: 0),
    cardTheme: CardThemeData(
      color: kSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

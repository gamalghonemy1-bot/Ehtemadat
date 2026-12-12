import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kNavy = Color(0xFF0B1F3A);
const kGold = Color(0xFFD9A441);
const kSurface = Color(0xFF12294A);

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: kNavy,
    colorScheme: const ColorScheme.dark(primary: kGold, surface: kSurface),
    textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
    appBarTheme: const AppBarTheme(backgroundColor: kNavy, elevation: 0),
    cardTheme: CardThemeData(
      color: kSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

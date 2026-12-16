import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

// Palette "Spark": deep ink-to-royal-blue hero bands, clean white cards on a cool paper
// background, and an electric-yellow spark used only for the brand mark and the main
// floating action. Signal colours are reserved for approval status.
const kBg = Color(0xFFF4F6FB);
const kSurface = Color(0xFFFFFFFF);
const kRaised = Color(0xFFE8EDF7);
const kLine = Color(0xFFDDE3EF);
const kInk = Color(0xFF0B1F4B);
const kPrimary = Color(0xFF1D4ED8);
const kGold = kPrimary; // legacy name, same colour
const kSpark = Color(0xFFFFC21A);
const kOnPrimary = Color(0xFFFFFFFF);
const kText = Color(0xFF0F1B33);
const kMuted = Color(0xFF5A6A85);
const kTrack = Color(0x1A0F1B33);
const kOk = Color(0xFF0E8F5B);
const kWarn = Color(0xFFA16207);
const kBad = Color(0xFFD1293D);
const kRenew = Color(0xFFD9640B);

/// Vertical so the top edge matches the solid status-bar strip.
const kHeroGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [kInk, Color(0xFF1B45C4)],
);

/// Bundled by the CI build (assets/fonts). If it is missing the system font is used.
const kFont = 'Tajawal';

ThemeData buildTheme() {
  final base = ThemeData(brightness: Brightness.light, useMaterial3: true, fontFamily: kFont);
  final shape12 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  const btnText = TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700, fontSize: 13);

  return base.copyWith(
    scaffoldBackgroundColor: kBg,
    colorScheme: const ColorScheme.light(
      primary: kPrimary,
      onPrimary: kOnPrimary,
      secondary: kPrimary,
      surface: kSurface,
      onSurface: kText,
      outline: kLine,
    ),
    textTheme: base.textTheme.apply(bodyColor: kText, displayColor: kText),
    dividerColor: kLine,
    appBarTheme: const AppBarTheme(
      backgroundColor: kInk,
      foregroundColor: kOnPrimary,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: kFont, fontSize: 19, fontWeight: FontWeight.w700, color: kOnPrimary),
    ),
    cardTheme: CardThemeData(
      color: kSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: kLine),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: kSurface,
      indicatorColor: kPrimary.withOpacity(.12),
      height: 66,
      labelTextStyle: WidgetStateProperty.resolveWith((st) => TextStyle(
            fontFamily: kFont,
            fontSize: 12,
            fontWeight: st.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: st.contains(WidgetState.selected) ? kPrimary : kMuted,
          )),
      iconTheme: WidgetStateProperty.resolveWith((st) =>
          IconThemeData(color: st.contains(WidgetState.selected) ? kPrimary : kMuted)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(backgroundColor: kPrimary, foregroundColor: kOnPrimary, textStyle: btnText, shape: shape12),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kPrimary,
        side: const BorderSide(color: kPrimary, width: 1),
        textStyle: btnText,
        shape: shape12,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: kPrimary, textStyle: btnText),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected) ? kPrimary : kSurface),
        foregroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected) ? kOnPrimary : kText),
        side: const WidgetStatePropertyAll(BorderSide(color: kLine)),
        textStyle: const WidgetStatePropertyAll(btnText),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kSurface,
      hintStyle: const TextStyle(color: kMuted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kLine)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kLine)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kPrimary, width: 1.5)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kSpark,
      foregroundColor: kInk,
      extendedTextStyle: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700),
    ),
  );
}

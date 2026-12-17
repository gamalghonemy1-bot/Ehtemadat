import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

// Palette "Warm ink": warm paper background, butter-yellow header bands, white cards with
// soft warm borders, near-black ink for actions, pastel tiles for icons and status.
const kBg = Color(0xFFF5F3EE);
const kSurface = Color(0xFFFFFFFF);
const kRaised = Color(0xFFEFEBE2);
const kLine = Color(0xFFE6E1D6);
const kLineStrong = Color(0xFFCFC9BB);
const kInk = Color(0xFF1C1F26);
const kPrimary = kInk;
const kGold = kPrimary; // legacy name: primary accent
const kOnPrimary = Color(0xFFFFFFFF);
const kHero = Color(0xFFFFEEC2);
const kAmber = Color(0xFFFFC53D);
const kSpark = kAmber;
const kText = kInk;
const kMuted = Color(0xFF6B6F78);
const kTrack = Color(0x141C1F26);

// Pastel tiles (background, icon / text colour)
const kTileYellow = Color(0xFFFDEDB8);
const kOnTileYellow = Color(0xFF6B4A00);
const kTileBlue = Color(0xFFDDE6FF);
const kOnTileBlue = Color(0xFF1B2B8A);
const kTileGreen = Color(0xFFD7F0E1);
const kOnTileGreen = Color(0xFF14532D);
const kTileRed = Color(0xFFF9D8DC);
const kOnTileRed = Color(0xFF9B1C26);
const kTileOrange = Color(0xFFFFE1CC);
const kOnTileOrange = Color(0xFF9A3A00);

// Status colours (edge bands, numbers)
const kOk = Color(0xFF1F8A55);
const kWarn = Color(0xFFB7791F);
const kBad = Color(0xFFC62F3E);
const kRenew = Color(0xFFE0681A);

/// Bundled by the CI build (assets/fonts). If it is missing the system font is used.
const kFont = 'Tajawal';

ThemeData buildTheme() {
  final base = ThemeData(brightness: Brightness.light, useMaterial3: true, fontFamily: kFont);
  RoundedRectangleBorder shape(double r) => RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
  const btnText = TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700, fontSize: 13);

  return base.copyWith(
    scaffoldBackgroundColor: kBg,
    colorScheme: const ColorScheme.light(
      primary: kInk,
      onPrimary: kOnPrimary,
      secondary: kAmber,
      surface: kSurface,
      onSurface: kText,
      outline: kLine,
    ),
    textTheme: base.textTheme.apply(bodyColor: kText, displayColor: kText),
    dividerColor: kLine,
    appBarTheme: AppBarTheme(
      backgroundColor: kHero,
      foregroundColor: kInk,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 64,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(28))),
      titleTextStyle: const TextStyle(fontFamily: kFont, fontSize: 19, fontWeight: FontWeight.w700, color: kInk),
    ),
    cardTheme: CardThemeData(
      color: kSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: kLine)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: kSurface,
      indicatorColor: kHero,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((st) => TextStyle(
            fontFamily: kFont,
            fontSize: 12,
            fontWeight: st.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: st.contains(WidgetState.selected) ? kInk : kMuted,
          )),
      iconTheme: WidgetStateProperty.resolveWith((st) => IconThemeData(color: st.contains(WidgetState.selected) ? kInk : kMuted)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(backgroundColor: kInk, foregroundColor: kOnPrimary, textStyle: btnText, shape: shape(14)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kInk,
        side: const BorderSide(color: kLineStrong),
        textStyle: btnText,
        shape: shape(14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: kInk, textStyle: btnText)),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((st) => st.contains(WidgetState.selected) ? kInk : kSurface),
        foregroundColor: WidgetStateProperty.resolveWith((st) => st.contains(WidgetState.selected) ? kOnPrimary : kText),
        side: const WidgetStatePropertyAll(BorderSide(color: kLine)),
        textStyle: const WidgetStatePropertyAll(btnText),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kSurface,
      hintStyle: const TextStyle(color: kMuted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: kLine)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: kLine)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: kInk, width: 1.5)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kAmber,
      foregroundColor: kInk,
      extendedTextStyle: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700),
    ),
  );
}

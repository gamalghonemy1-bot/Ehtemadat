import 'package:flutter/material.dart';

// Palette: neutral charcoal base, electric blue used only for actions and identity,
// signal colours reserved for approval status.
const kNavy = Color(0xFF0D1117); // app background (also used as text colour on the primary)
const kSurface = Color(0xFF161B22);
const kRaised = Color(0xFF1F2630);
const kLine = Color(0xFF2B3441);
const kPrimary = Color(0xFF3B9EFF);
const kGold = kPrimary; // legacy name, same colour
const kText = Color(0xFFE6EDF3);
const kMuted = Color(0xFF8B98A8);
const kOk = Color(0xFF3FB950);
const kWarn = Color(0xFFD29922);
const kBad = Color(0xFFF85149);
const kRenew = Color(0xFFDB6D28);

/// Bundled by the CI build (assets/fonts). If it is missing the system font is used.
const kFont = 'Tajawal';

ThemeData buildTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true, fontFamily: kFont);
  final shape12 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  const btnText = TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700, fontSize: 13);

  return base.copyWith(
    scaffoldBackgroundColor: kNavy,
    colorScheme: const ColorScheme.dark(
      primary: kGold,
      onPrimary: kNavy,
      secondary: kGold,
      surface: kSurface,
      onSurface: kText,
      outline: kLine,
    ),
    textTheme: base.textTheme.apply(bodyColor: kText, displayColor: kText),
    dividerColor: kLine,
    appBarTheme: const AppBarTheme(
      backgroundColor: kNavy,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: kFont, fontSize: 19, fontWeight: FontWeight.w700, color: kText),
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
      indicatorColor: kGold.withOpacity(.16),
      height: 66,
      labelTextStyle: WidgetStateProperty.resolveWith((st) => TextStyle(
            fontFamily: kFont,
            fontSize: 12,
            fontWeight: st.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: st.contains(WidgetState.selected) ? kGold : kMuted,
          )),
      iconTheme: WidgetStateProperty.resolveWith((st) =>
          IconThemeData(color: st.contains(WidgetState.selected) ? kGold : kMuted)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kNavy, textStyle: btnText, shape: shape12),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kGold,
        side: const BorderSide(color: kGold, width: 1),
        textStyle: btnText,
        shape: shape12,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: kGold, textStyle: btnText),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected) ? kGold : kSurface),
        foregroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected) ? kNavy : kText),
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
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kGold)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kGold,
      foregroundColor: kNavy,
      extendedTextStyle: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700),
    ),
  );
}

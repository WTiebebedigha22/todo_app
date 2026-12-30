import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const violet = Color(0xFF8B5CF6);
  static const lavender = Color(0xFFC4B5FD);
  static const lightBg = Color(0xFFF8F7FC);
  static const darkBg = Color(0xFF0B0A12);
  static const darkSurface = Color(0xFF161422);
  static const darkBorder = Color(0xFF242136);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final bg = dark ? darkBg : lightBg;
    final surface = dark ? darkSurface : Colors.white;
    final text = dark ? const Color(0xFFF4F1FF) : const Color(0xFF25213A);
    final muted = dark ? const Color(0xFFA7A1BC) : const Color(0xFF6E6A85);
    final border = dark ? darkBorder : const Color(0xFFEAE7F2);
    final scheme = ColorScheme.fromSeed(
      seedColor: violet, brightness: brightness,
      surface: surface, primary: violet,
    );
    return ThemeData(
      useMaterial3: true, brightness: brightness, colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: GoogleFonts.interTextTheme().apply(bodyColor: text, displayColor: text),
      appBarTheme: AppBarTheme(
        backgroundColor: bg, foregroundColor: text, elevation: 0,
        surfaceTintColor: Colors.transparent, centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface, elevation: 0, surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: border)),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: dark ? const Color(0xFF201D30) : const Color(0xFFF8F7FC),
        hintStyle: TextStyle(color: muted), labelStyle: TextStyle(color: muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: violet, width: 1.4)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.redAccent)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        backgroundColor: violet, foregroundColor: Colors.white, elevation: 0,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700),
      )),
      dividerColor: border,
    );
  }
}

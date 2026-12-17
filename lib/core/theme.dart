import 'package:flutter/material.dart';

const brown = Color(0xFF5C4033);
const cream = Color(0xFFF7F0E6);
const beige = Color(0xFFD9B99B);
const muted = Color(0xFF8A7669);
const green = Color(0xFF55745A);
const red = Color(0xFFB44B42);

const pagePadding = EdgeInsets.all(18);

const pageTitleStyle = TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.w800,
  color: brown,
);
const sectionTitleStyle = TextStyle(
  fontSize: 21,
  fontWeight: FontWeight.w800,
  color: brown,
);
const captionStyle = TextStyle(color: muted, fontSize: 12);

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: brown,
      primary: brown,
      secondary: beige,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: brown,
      elevation: 0,
    ),
    cardTheme: const CardThemeData(color: Colors.white, elevation: 0),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(backgroundColor: brown),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

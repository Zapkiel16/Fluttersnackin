import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'snack_page_transitions.dart';

// Warna diambil dari CSS web Laravel (public/css/*.css).
const coklat = Color(0xFFA65510);
const coklatNavbar = Color(0xFFA95708);
const krem = Color(0xFFFFFDE9);
const kremKartu = Color(0xFFF9F4D6);
const kremInput = Color(0xFFEBE8C8);
const gelap = Color(0xFF3A230F);
const gelapKategori = Color(0xFF432A14);
const garisKartu = Color(0xFF352B23);
const inputAuthBg = Color(0xFFF6F0D2);
const inputAuthGaris = Color(0xFF645A30);
const logoPeach = Color(0xFFFFD9C7);
const merah = Color(0xFFA3342E);
const merahMuda = Color(0xFFF8D7D7);
const hijau = Color(0xFF4C8C2B);
const hijauMuda = Color(0xFFE3F4D8);
const hijauTua = Color(0xFF2E6B1A);
const oranye = Color(0xFFC77A12);
const abuTeks = Color(0xFF78634D);

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: krem,
    colorScheme: ColorScheme.fromSeed(
      seedColor: coklat,
      primary: coklat,
    ),
  );

  return base.copyWith(
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
      bodyColor: gelap,
      displayColor: gelap,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: coklat,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: coklat,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0x73A65510),
        disabledForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    ),

    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: gelap,
    ),

    // Transisi otomatis untuk seluruh MaterialPageRoute.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: SnackPageTransitionsBuilder(),
        TargetPlatform.iOS: SnackPageTransitionsBuilder(),
        TargetPlatform.linux: SnackPageTransitionsBuilder(),
        TargetPlatform.macOS: SnackPageTransitionsBuilder(),
        TargetPlatform.windows: SnackPageTransitionsBuilder(),
        TargetPlatform.fuchsia: SnackPageTransitionsBuilder(),
      },
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final customer = ThemeData(
    fontFamily: GoogleFonts.poppins().fontFamily,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color.fromARGB(255, 134, 90, 217),
    ),
  );

  static final business = ThemeData(
    fontFamily: GoogleFonts.poppins().fontFamily,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color.fromARGB(255, 62, 127, 224),
    ),
  );
}

class AppColor {
  static final customerMain = const Color.fromARGB(255, 134, 90, 217);

  static final businessMain = const Color.fromARGB(255, 62, 127, 224);
}

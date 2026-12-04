import 'package:flutter/material.dart';

class AppTheme {
  static final customer = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color.fromARGB(255, 134, 90, 217),
    ),
  );

  static final business = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color.fromARGB(255, 62, 127, 224),
    ),
  );
}

import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF0B6E99);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          isDense: true,
        ),
        cardTheme: const CardThemeData(margin: EdgeInsets.zero),
      );

  /// Warna garis grafik (dibedakan per parameter, dipakai berurutan)
  static const List<Color> chartPalette = [
    Color(0xFF2A78D6), Color(0xFFE5484D), Color(0xFF30A46C), Color(0xFFF76B15),
    Color(0xFF8E4EC6), Color(0xFF12A594), Color(0xFFD6409F), Color(0xFF946800),
    Color(0xFF5B5BD6), Color(0xFF6E6E6E),
  ];
}

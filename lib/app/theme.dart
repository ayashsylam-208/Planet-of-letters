import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: Colors.deepPurple,
    brightness: Brightness.light,
  );

  return base.copyWith(
    scaffoldBackgroundColor: const Color(0xFFF7F7FF),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: Color(0xFF1F1F2E),
    ),
    textTheme: base.textTheme.apply(
      bodyColor: const Color(0xFF1F1F2E),
      displayColor: const Color(0xFF1F1F2E),
    ),
  );
}

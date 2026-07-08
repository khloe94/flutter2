import 'package:flutter/material.dart';

class AppTheme {
  static const Color green = Color(0xFF1D9E75);
  static const Color greenDark = Color(0xFF0F6E56);
  static const Color greenLight = Color(0xFFE1F5EE);
  static const Color adminBlue = Color(0xFF3f51b5);
  static const Color adminLight = Color(0xFFe8eaf6);
  static const Color red = Color(0xFFE24B4A);
  static const Color amber = Color(0xFFBA7517);
  static const Color bg = Color(0xFFF4F6F9);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green),
        scaffoldBackgroundColor: bg,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1a1a1a),
          elevation: 0,
          titleTextStyle: TextStyle(
              color: Color(0xFF1a1a1a),
              fontSize: 17,
              fontWeight: FontWeight.w600),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8F8F8),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: green, width: 1.5)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          labelStyle: const TextStyle(color: Color(0xFF888888), fontSize: 14),
        ),
      );
}

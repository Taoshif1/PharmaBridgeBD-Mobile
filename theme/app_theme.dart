import 'package:flutter/material.dart';

const Color brandNavy = Color(0xFF142A3A);
const Color brandTeal = Color(0xFF0E817B);
const Color brandMint = Color(0xFFDDF3F0);
const Color appCanvas = Color(0xFFF5F8F9);
const Color mutedText = Color(0xFF637782);
const Color appBorder = Color(0xFFDCE5E8);

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: brandTeal),
        scaffoldBackgroundColor: appCanvas,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: brandNavy,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: appBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: appBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: brandTeal, width: 1.5),
          ),
        ),
      );
}

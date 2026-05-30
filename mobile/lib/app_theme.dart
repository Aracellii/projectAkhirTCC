import 'package:flutter/material.dart';

class AppTheme {
  // Palette utama yang diselaraskan dengan website
  static const Color green400 = Color(0xFF4ADE80);
  static const Color green500 = Color(0xFF22C55E);
  static const Color green600 = Color(0xFF16A34A);
  static const Color green700 = Color(0xFF15803D);
  static const Color teal500 = Color(0xFF14B8A6);
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate900 = Color(0xFF0F172A);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      // Mengatur skema warna utama aplikasi
      colorScheme: const ColorScheme.light(
        primary: green600,
        secondary: teal500,
        surface: Colors.white,
        background: slate50, // Mengubah default background Scaffold
      ),

      // Mengatur tema untuk Scaffold secara global
      scaffoldBackgroundColor: slate50,

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: slate900,
        elevation: 0,
      ),

      // Mengatur tema untuk semua ElevatedButton
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: green600,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),

      // Mengatur tema untuk semua BottomNavigationBar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: slate900,
        selectedItemColor: green400,
        unselectedItemColor: slate400,
        type: BottomNavigationBarType.fixed,
      ),

      // Mengatur tema default untuk Input/TextField
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: green600),
        prefixIconColor: green600,
        suffixIconColor: green600,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: green500, width: 2),
        ),
      ),
    );
  }
}

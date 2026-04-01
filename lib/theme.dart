import 'package:flutter/material.dart';

class AppTheme {
  // 1. WARNA UTAMA (BACKGROUND & GRADIENT)
  static const Color forestGold = Color(0xFFFFD94E);
  static const Color forestGreen = Color(0xFF2F4F2F);
  static const Color darkGreen = Color(0xFF223322);

  // 2. WARNA BINGKAI & LOGAM (BUTTON & BORDER)
  static const Color polishedBronze = Color(0xFFCD7F32);
  static const Color darkBronze = Color(0xFF8C5523);
  static const Color lightCopper = Color(0xFFE5A870); 

  // 3. WARNA AKSEN & ELEMEN (ICON & ISI BUTTON)
  static const Color warmOrange = Color(0xFFFFA500);
  static const Color darkBrown = Color(0xFF5D4037);
  static const Color raspberryRed = Color(0xFFD32F2F);
  static const Color berryBlue = Color(0xFF1976D2);
  static const Color magicGlow = Color(0xFFFFF59D);

  // 4. WARNA UI & TEKS
  static const Color textWhite = Colors.white;
  static Color glassBlack = Colors.black.withOpacity(0.6); // Hitam transparan

  // --- THEME DATA UNTUK MATERIAL APP ---
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: polishedBronze,
      scaffoldBackgroundColor: forestGreen, // Warna dasar kalau nggak pakai gambar
      fontFamily: 'Poppins', // Pastikan font ini udah di-import di pubspec.yaml ya

      // Pengaturan Warna Bawaan Flutter
      colorScheme: const ColorScheme.light(
        primary: polishedBronze,
        secondary: warmOrange,
        surface: forestGreen,
        background: darkGreen,
      ),

      // Tampilan Teks Default
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: textWhite, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: 2),
        titleLarge: TextStyle(color: textWhite, fontSize: 20, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: textWhite, fontSize: 16),
        bodyMedium: TextStyle(color: Colors.white70, fontSize: 14),
      ),

      // Tampilan Default Button (Biar seragam semua)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: polishedBronze, // Warna tombol
          foregroundColor: textWhite, // Warna teks di dalam tombol
          shadowColor: Colors.black45,
          elevation: 8,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16), // Ujung tombol agak membulat
            side: const BorderSide(color: lightCopper, width: 2), // Bingkai tembaga
          ),
        ),
      ),
    );
  }

  // --- WIDGET UNTUK BACKGROUND GRADIENT (TINGGAL PANGGIL) ---
  static BoxDecoration get gradientBackground {
    return const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          forestGold,
          forestGreen,
          darkGreen,
        ],
        stops: [0.0, 0.5, 1.0], // Porsi warnanya
      ),
    );
  }
}
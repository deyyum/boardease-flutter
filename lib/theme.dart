import 'package:flutter/material.dart';

// Reference Palette (Warm Olive, Alabaster, Terracotta, Greige)
const kOlive = Color(0xFF8E906B);
const kOliveDark = Color(0xFF6B6D4E);
const kTerracotta = Color(0xFFDFAA7E);
const kTerracottaDark = Color(0xFFC58A5B);
const kAlabaster = Color(0xFFF6F4EE);
const kGreige = Color(0xFFD8D5C8);
const kWarmStone = Color(0xFFF3F2EE);
const kSageSoft = Color(0xFFE7E4D8);
const kInk = Color(0xFF23221E);
const kMuted = Color(0xFF8C897E);

const kPaid = Color(0xFF6E8B57);
const kUnpaid = Color(0xFFDFAA7E);
const kOverdue = Color(0xFFC85A4B);

Color statusColor(String status) {
  switch (status) {
    case 'Paid':
      return kPaid;
    case 'Overdue':
      return kOverdue;
    default:
      return kTerracottaDark;
  }
}

Color statusBgColor(String status) {
  switch (status) {
    case 'Paid':
      return const Color(0xFFE8EFE2);
    case 'Overdue':
      return const Color(0xFFF9E4E0);
    default:
      return const Color(0xFFFAF0E6);
  }
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: kAlabaster,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kOlive,
      primary: kOlive,
      secondary: kTerracotta,
      surface: Colors.white,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: kInk,
        letterSpacing: -0.6,
        height: 1.15,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: kInk,
        letterSpacing: -0.5,
        height: 1.2,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: kInk,
        letterSpacing: -0.2,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: kInk,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: kInk,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: kMuted,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kAlabaster,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: kInk,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kOlive,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle: const TextStyle(color: kMuted, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: kOlive, width: 1.5),
      ),
    ),
  );
}

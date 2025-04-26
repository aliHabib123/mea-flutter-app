import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Extension to add custom text styles to TextTheme
extension CustomTextTheme on TextTheme {
  // Base Amalfi Coast style
  TextStyle get displayAmalfi => amalfiCoast();

  // Customizable Amalfi Coast method that accepts parameters
  TextStyle amalfiCoast({
    double fontSize = 36,
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 0.5,
    Color? color,
    TextDecoration? decoration,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'AmalfiCoast',
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      decoration: decoration,
      height: height,
    );
  }
}

class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  // Brand colors
  static const Color meaRed = Color(0xFFC21539);
  static const Color meaYellow = Color(0xFFFECC04);
  static const Color meaGrey = Color(0xFFEAEAEA);
  static const Color meaGreen = Color(0xFF2BA83D);
  static const Color meaBlue = Color(0xFF233767);

  // Brand Secondary Colors
  static const Color meaRedSecondary = Color(0xFFE50F43);

  // Brand colors with opacity
  static final Color meaRedOpacity10 = Color(0x1AC21539); // 10% opacity
  static final Color meaRedOpacity20 = Color(0x33C21539); // 20% opacity
  static final Color meaRedOpacity30 = Color(0x4DC21539); // 30% opacity
  static final Color meaRedOpacity40 = Color(0x66C21539); // 40% opacity
  static final Color meaRedOpacity50 = Color(0x80C21539); // 50% opacity
  static final Color meaRedOpacity60 = Color(0x99C21539); // 60% opacity
  static final Color meaRedOpacity70 = Color(0xB3C21539); // 70% opacity
  static final Color meaRedOpacity80 = Color(0xCCC21539); // 80% opacity
  static final Color meaRedOpacity90 = Color(0xE6C21539); // 90% opacity

  static final Color meaGreenOpacity10 = const Color(0x1A2BA83D); // 10% opacity
  static final Color meaGreenOpacity20 = const Color(0x332BA83D); // 20%
  static final Color meaGreenOpacity30 = const Color(0x4D2BA83D); // 30%
  static final Color meaGreenOpacity40 = const Color(0x662BA83D); // 40%
  static final Color meaGreenOpacity50 = const Color(0x802BA83D); // 50%
  static final Color meaGreenOpacity60 = const Color(0x992BA83D); // 60%
  static final Color meaGreenOpacity70 = const Color(0xB32BA83D); // 70%
  static final Color meaGreenOpacity80 = const Color(0xCC2BA83D); // 80%
  static final Color meaGreenOpacity90 = const Color(0xE62BA83D); // 90%
  // Opacity variants
  static final Color meaRedOpacity75 = meaRed.withAlpha(191);

  // App theme
  static final ThemeData theme = ThemeData(
    scaffoldBackgroundColor: Colors.white,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      elevation: 8,
      selectedIconTheme: const IconThemeData(size: 28),
      unselectedIconTheme: const IconThemeData(size: 24),
      selectedLabelStyle: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey.shade600,
    ),
    textTheme: TextTheme(
      // Headlines and titles using Playfair Display
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 32,
        fontWeight: FontWeight.bold,
      ),
      displayMedium: GoogleFonts.playfairDisplay(
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
      displaySmall: GoogleFonts.playfairDisplay(
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),

      // Subtitles and medium emphasis using Poppins
      headlineLarge: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),

      // Body text using Poppins
      bodyLarge: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.normal,
      ),
      bodyMedium: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.normal,
      ),
      bodySmall: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.normal,
      ),
    ),
  );
}

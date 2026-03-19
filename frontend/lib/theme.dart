import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFF4CAF50);
  static const Color background = Color(0xFFF7F9FB);
  static const Color card = Colors.white;
  static const Color accentBlue = Color(0xFFB9E3FF);
  static const Color textPrimary = Color(0xFF183028);
  static const Color textMuted = Color(0xFF70848A);
  static const Color safe = Color(0xFF3FAF61);
  static const Color suspicious = Color(0xFFF4B942);
  static const Color danger = Color(0xFFE46363);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [
      Color(0xFF4CAF50),
      Color(0xFF78D5A2),
      Color(0xFFAFDFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pageGradient = LinearGradient(
    colors: [
      Color(0xFFF7F9FB),
      Color(0xFFF9FCFF),
      Color(0xFFF2FFF4),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static ThemeData get lightTheme {
    final baseText = GoogleFonts.manropeTextTheme();
    final displayText = GoogleFonts.outfitTextTheme(baseText);

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.light,
        primary: primary,
        surface: card,
        surfaceTint: Colors.white,
      ),
      scaffoldBackgroundColor: background,
      textTheme: displayText.copyWith(
        headlineLarge: displayText.headlineLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        headlineMedium: displayText.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        headlineSmall: displayText.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        titleLarge: displayText.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(
          color: textPrimary,
          height: 1.45,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          color: textMuted,
          height: 1.45,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primary.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: primary, width: 1.4),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white.withOpacity(0.96),
        indicatorColor: primary.withOpacity(0.14),
        labelTextStyle: MaterialStateProperty.resolveWith(
          (states) => TextStyle(
            fontWeight: states.contains(MaterialState.selected)
                ? FontWeight.w700
                : FontWeight.w600,
            color: textPrimary,
          ),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static BoxDecoration softCardDecoration({
    Color? color,
    BorderRadius? radius,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: color ?? Colors.white,
      borderRadius: radius ?? BorderRadius.circular(24),
      boxShadow: shadows ??
          [
            BoxShadow(
              color: const Color(0xFF89B2A0).withOpacity(0.08),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
      border: Border.all(color: Colors.white.withOpacity(0.85)),
    );
  }

  static Color riskColor(String level) {
    switch (level.toLowerCase()) {
      case 'dangerous':
        return danger;
      case 'suspicious':
        return suspicious;
      default:
        return safe;
    }
  }
}

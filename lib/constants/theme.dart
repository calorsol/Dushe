import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // 主色板
  static const Color bgDark = Color(0xFF070913);
  static const Color panelColor = Color(0xFF101325);
  static const Color panelColorLight = Color(0xFF1F2343);
  static const Color primaryPink = Color(0xFFFB7185);
  static const Color primaryOrange = Color(0xFFF97316);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFA6AECF);
  static const Color borderColor = Color(0x12FFFFFF); // 0.07 opacity
  static const Color accentBorder = Color(0x33F87171); // 0.2 opacity

  // 渐变
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment(-0.5, -0.5),
    end: Alignment(1, 1),
    colors: [primaryPink, primaryOrange],
  );

  static const LinearGradient selectedGradient = LinearGradient(
    begin: Alignment(-0.5, -0.5),
    end: Alignment(1, 1),
    colors: [
      Color(0x2EFB7185), // rgba(251,113,133,0.18)
      Color(0x19F97316), // rgba(249,115,22,0.1)
    ],
  );

  // 情绪颜色
  static const Color angryColor = Color(0xFFEF4444);
  static const Color sarcasticColor = Color(0xFFA855F7);
  static const Color gentleColor = Color(0xFFF472B6);
  static const Color shockedColor = Color(0xFFFACC15);

  // 深色主题
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: primaryPink,
        secondary: primaryOrange,
        surface: panelColor,
        onSurface: textPrimary,
        onPrimary: Colors.white,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.5,
          color: textPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textSecondary,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 2.0,
          color: textSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bgDark,
        foregroundColor: textPrimary,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: panelColor.withOpacity(0.86),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: borderColor),
        ),
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgDark.withOpacity(0.48),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: primaryPink),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: textSecondary, fontSize: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      useMaterial3: true,
    );
  }

  // 浅色主题（可选）
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F5F7),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFE11D48),
        secondary: Color(0xFFEA580C),
        surface: Colors.white,
        onSurface: Color(0xFF1E293B),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.5,
          color: Color(0xFF1E293B),
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E293B),
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          color: Color(0xFF1E293B),
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: Color(0xFF64748B),
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 2.0,
          color: Color(0xFF64748B),
        ),
      ),
      useMaterial3: true,
    );
  }
}

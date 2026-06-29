import 'package:flutter/material.dart';

enum ThemeType { royalGold, royalEmerald, oledNight, vintageSepia, softNavy, neutralGrey }

class AppTheme {
  // ==========================================
  // DESIGN SYSTEM TOKENS (Unified Architecture)
  // ==========================================
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 16.0;
  static const double radiusLarge = 24.0;
  static const double radiusOrnate = 30.0;

  static const double spacingSmall = 8.0;
  static const double spacingMedium = 16.0;
  static const double spacingLarge = 24.0;

  static const double glassBlur = 20.0;
  static const double glassOpacityLight = 0.45;
  static const double glassOpacityDark = 0.25;

  static const Color luxuryGold = Color(0xFFD4AF37); // Gold accent
  static const Color luxuryEmerald = Color(0xFF006400); // Islamic Green

  // Common Text Styles Builder
  static TextTheme _buildTextTheme(Color primaryColor, Color bodyColor, String fontFamily) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: primaryColor,
      ),
      displayMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: primaryColor,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: bodyColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.normal,
        color: bodyColor,
      ),
      // Specialized for Quran Text
      headlineLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.bold,
        height: 1.8,
        color: primaryColor,
      ),
      // Specialized for Tafseer
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w500,
        height: 1.6,
        color: bodyColor,
      ),
    );
  }

  // 1. Royal Gold Theme Builder (الذهبي الملكي / الكريمي)
  static ThemeData buildRoyalGold(String fontFamily) {
    const primaryColor = luxuryEmerald;
    const backgroundColor = Color(0xFFFAF0E6); // Soft Cream
    const surfaceColor = Color(0xFFFDF5E6); 
    const bodyColor = Color(0xFF2B2B2B);

    return ThemeData(
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      cardColor: surfaceColor,
      canvasColor: surfaceColor,
      textTheme: _buildTextTheme(primaryColor, bodyColor, fontFamily),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryColor),
        titleTextStyle: TextStyle(fontFamily: 'Amiri', color: primaryColor, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: luxuryGold,
        surface: surfaceColor,
        onSurface: bodyColor,
      ),
    );
  }

  // 2. OLED Night Theme Builder (الأسود الحالك العميق)
  static ThemeData buildOledNight(String fontFamily) {
    const primaryColor = luxuryGold;
    const backgroundColor = Color(0xFF000000); // True Black for OLED
    const surfaceColor = Color(0xFF121212); // Deep Grey
    const bodyColor = Color(0xFFE0E0E0);

    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      cardColor: surfaceColor,
      canvasColor: surfaceColor,
      textTheme: _buildTextTheme(primaryColor, bodyColor, fontFamily),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryColor),
        titleTextStyle: TextStyle(fontFamily: 'Amiri', color: primaryColor, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: Color(0xFF2C3E50),
        surface: surfaceColor,
        onSurface: bodyColor,
      ),
    );
  }

  // 2.5 Royal Emerald Theme Builder (الزمردي الملكي الفاخر)
  static ThemeData buildRoyalEmerald(String fontFamily) {
    const primaryColor = Color(0xFFC5A059); // Muted Gold
    const backgroundColor = Color(0xFF0A192F); // Midnight Blue base
    const surfaceColor = Color(0xFF064E3B); // Deep Emerald surface
    const bodyColor = Color(0xFFE8F1EC); // Soft green-white text

    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      cardColor: surfaceColor,
      canvasColor: surfaceColor,
      textTheme: _buildTextTheme(primaryColor, bodyColor, fontFamily),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryColor),
        titleTextStyle: TextStyle(fontFamily: 'Amiri', color: primaryColor, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: Color(0xFFCD7F32), // Bronze
        surface: surfaceColor,
        onSurface: bodyColor,
      ),
    );
  }

  // 3. Vintage Sepia Theme Builder (ورق البردي / القراءة المريحة)
  static ThemeData buildVintageSepia(String fontFamily) {
    const primaryColor = Color(0xFF5C4033); // Dark Sepia
    const backgroundColor = Color(0xFFF4ECD8); // Aged Paper / Sepia
    const surfaceColor = Color(0xFFE8D396);
    const bodyColor = Color(0xFF3B2F2F); // Very Dark Brown

    return ThemeData(
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      cardColor: surfaceColor,
      canvasColor: surfaceColor,
      textTheme: _buildTextTheme(primaryColor, bodyColor, fontFamily),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryColor),
        titleTextStyle: TextStyle(fontFamily: 'Amiri', color: primaryColor, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: Color(0xFFCD853F),
        surface: surfaceColor,
        onSurface: bodyColor,
      ),
    );
  }

  // 4. Soft Navy Theme Builder (الكحلي الهادئ)
  static ThemeData buildSoftNavy(String fontFamily) {
    const primaryColor = luxuryGold;
    const backgroundColor = Color(0xFF0F172A); // Slate 900
    const surfaceColor = Color(0xFF1E293B); // Slate 800
    const bodyColor = Color(0xFFE2E8F0); // Slate 200

    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      cardColor: surfaceColor,
      canvasColor: surfaceColor,
      textTheme: _buildTextTheme(primaryColor, bodyColor, fontFamily),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryColor),
        titleTextStyle: TextStyle(fontFamily: 'Amiri', color: primaryColor, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: Color(0xFF38BDF8), // Light Blue accent
        surface: surfaceColor,
        onSurface: bodyColor,
      ),
    );
  }

  // 5. Neutral Grey Theme Builder (الرمادي المحايد)
  static ThemeData buildNeutralGrey(String fontFamily) {
    const primaryColor = Color(0xFF111827); // Gray 900
    const backgroundColor = Color(0xFFF3F4F6); // Gray 100
    const surfaceColor = Color(0xFFFFFFFF); // White
    const bodyColor = Color(0xFF374151); // Gray 700

    return ThemeData(
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      cardColor: surfaceColor,
      canvasColor: surfaceColor,
      textTheme: _buildTextTheme(primaryColor, bodyColor, fontFamily),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryColor),
        titleTextStyle: TextStyle(fontFamily: 'Amiri', color: primaryColor, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: Color(0xFF6B7280), // Gray 500
        surface: surfaceColor,
        onSurface: bodyColor,
      ),
    );
  }

  // Helper method to get theme by enum with optional custom fontFamily
  static ThemeData getTheme(ThemeType type, {String fontFamily = 'Amiri'}) {
    switch (type) {
      case ThemeType.royalGold:
        return buildRoyalGold(fontFamily);
      case ThemeType.royalEmerald:
        return buildRoyalEmerald(fontFamily);
      case ThemeType.oledNight:
        return buildOledNight(fontFamily);
      case ThemeType.vintageSepia:
        return buildVintageSepia(fontFamily);
      case ThemeType.softNavy:
        return buildSoftNavy(fontFamily);
      case ThemeType.neutralGrey:
        return buildNeutralGrey(fontFamily);
    }
  }

  // Default theme references for backward compatibility
  static ThemeData get royalGold => buildRoyalGold('Amiri');
  static ThemeData get oledNight => buildOledNight('Amiri');
  static ThemeData get vintageSepia => buildVintageSepia('Amiri');
  static ThemeData get softNavy => buildSoftNavy('Amiri');
  static ThemeData get neutralGrey => buildNeutralGrey('Amiri');
}

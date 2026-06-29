import 'package:flutter/material.dart';

class QuranHelpers {
  /// Format Ayah number with End of Ayah symbol
  static String formatAyahNumber(int number) {
    const westernDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    final numberStr = number.toString();
    final buffer = StringBuffer();
    // Prefix with End of Ayah symbol (U+06DD)
    buffer.write('\u06DD');
    for (int i = 0; i < numberStr.length; i++) {
      buffer.write(westernDigits[int.parse(numberStr[i])]);
    }
    return buffer.toString();
  }

  /// Get the standard CDN URL for a Madinah Mushaf page (Network Fallback)
  static String getPageUrl(int pageNumber, {String riwaya = 'hafs'}) {
    final paddedNumber = pageNumber.toString().padLeft(3, '0');
    if (riwaya == 'warsh') {
      return 'https://cdn.jsdelivr.net/gh/QuranHub/quran-pages-images@main/kfgqpc/warsh/$pageNumber.jpg';
    }
    // Default Hafs
    return 'https://cdn.jsdelivr.net/gh/GovarJabbar/Quran-PNG@master/$paddedNumber.png';
  }

  /// Get the local asset path for a Mushaf page (Offline Storage)
  static String getPagePath(int pageNumber, {String riwaya = 'hafs'}) {
    final paddedNumber = pageNumber.toString().padLeft(3, '0');
    if (riwaya == 'warsh') {
      return 'assets/images/quran/warsh/$pageNumber.webp';
    }
    // Default Hafs
    return 'assets/images/quran/hafs/$paddedNumber.webp';
  }

  /// Get color filter based on the selected reading mode
  static ColorFilter? getReadingModeFilter(int mode, Brightness brightness) {
    switch (mode) {
      case 1: // Sepia / Creamy
        return const ColorFilter.mode(
          Color(0xFFF4ECD8), // Creamy vintage paper
          BlendMode.multiply,
        );
      case 2: // Dimmed / Grey
        return const ColorFilter.mode(
          Color(0xFFD3D3D3), // Dimmed grey
          BlendMode.multiply,
        );
      case 3: // OLED Black (Invert)
        return const ColorFilter.matrix(<double>[
          -1,  0,  0, 0, 255, // Red
           0, -1,  0, 0, 255, // Green
           0,  0, -1, 0, 255, // Blue
           0,  0,  0, 1,   0, // Alpha
        ]);
      case 0: // Default
      default:
        if (brightness == Brightness.dark) {
          return const ColorFilter.matrix(<double>[
            -1,  0,  0, 0, 255,
             0, -1,  0, 0, 255,
             0,  0, -1, 0, 255,
             0,  0,  0, 1,   0,
          ]);
        }
        return const ColorFilter.mode(
          Colors.white,
          BlendMode.multiply,
        );
    }
  }

  /// Helper to map Juz to name
  static String getJuzName(int juz) {
    return 'الجزء ${formatAyahNumber(juz).replaceAll('\u06DD', '')}';
  }

  /// Get Surah Name by Page
  static String getSurahNameFromPage(int page, List<dynamic> surahs) {
    for (var surah in surahs) {
      if (surah.ayahs.any((ayah) => ayah.page == page)) {
        return surah.name;
      }
    }
    return '';
  }

  /// Get Juz Name by Page
  static String getJuzNameFromPage(int page, List<dynamic> surahs) {
    for (var surah in surahs) {
      for (var ayah in surah.ayahs) {
        if (ayah.page == page) {
          return getJuzName(ayah.juz);
        }
      }
    }
    return '';
  }
}

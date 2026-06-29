import 'dart:convert';
import 'dart:io';

String normalizeArabic(String text) {
  var t = text.replaceAll(RegExp(r'[\u0617-\u061A\u064B-\u0652\u06D6-\u06DC\u06DF-\u06E8\u06EA-\u06ED]'), ''); // remove tashkeel
  t = t.replaceAll('ٱ', 'ا');
  t = t.replaceAll('أ', 'ا');
  t = t.replaceAll('إ', 'ا');
  t = t.replaceAll('آ', 'ا');
  t = t.replaceAll('ة', 'ه');
  t = t.replaceAll('ى', 'ي');
  t = t.replaceAll('ؤ', 'و');
  t = t.replaceAll('ئ', 'ي');
  t = t.replaceAll('ـ', ''); // tatweel
  return t;
}

void main() {
  final quranStr = File('assets/data/quran_data.json').readAsStringSync();
  final quran = jsonDecode(quranStr)['surahs'] as List;

  final ahkamFile = File('assets/ahkam_database.json');
  final ahkamData = jsonDecode(ahkamFile.readAsStringSync()) as List;

  int fixedCount = 0;
  const int notFoundCount = 0;

  final Map<String, String> surahMap = {
    'آل عمران': 'ال عمران',
    'المؤمن (1)': 'غافر',
    'المؤمن': 'غافر',
    'الدّهر': 'الانسان',
    'الدهر': 'الانسان',
    'الإنشراح': 'الشرح',
    'الانشراح': 'الشرح',
  };

  for (var ahkam in ahkamData) {
    final String originalSurahName = ahkam['surahName'].toString().trim();
    String surahName = originalSurahName.replaceAll('سورة ', '').trim();
    if (surahName.startsWith('ق :')) {
        surahName = 'ق';
        ahkam['surahName'] = 'ق';
    }
    if (surahMap.containsKey(surahName)) {
        surahName = surahMap[surahName]!;
    }
    
    final String ahkamAyahText = ahkam['ayahText'].toString();
    final String normAhkam = normalizeArabic(ahkamAyahText);
    
    var quranSurah;
    for (var s in quran) {
      final String qName = normalizeArabic(s['name'].toString().replaceAll('سورة', '').replaceAll('سُورَةُ', '').trim());
      if (qName == normalizeArabic(surahName) || qName.contains(normalizeArabic(surahName)) || normalizeArabic(surahName).contains(qName)) {
        quranSurah = s;
        break;
      }
    }

    if (quranSurah != null) {
      final ayahs = quranSurah['ayahs'] as List;
      int bestMatchNumber = -1;
      int maxMatchLength = 0;
      
      final ahkamWords = normAhkam.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
      
      for (var ayah in ayahs) {
        final String normAyah = normalizeArabic(ayah['text'].toString());
        
        if (normAyah.contains(normAhkam)) {
           bestMatchNumber = ayah['numberInSurah'];
           break;
        } else if (normAhkam.contains(normAyah)) {
           bestMatchNumber = ayah['numberInSurah'];
           break;
        } else {
           int matches = 0;
           for(var w in ahkamWords) {
             if (w.length > 2 && normAyah.contains(w)) matches++;
           }
           if (matches > maxMatchLength && matches > 1) {
             maxMatchLength = matches;
             bestMatchNumber = ayah['numberInSurah'];
           }
        }
      }
      
      if (bestMatchNumber != -1) {
        ahkam['ayahNumber'] = bestMatchNumber.toString();
        fixedCount++;
      } else {
        // Just leave the 0
      }
    } else {
      print('Surah still not found: $surahName from $originalSurahName');
    }
  }

  ahkamFile.writeAsStringSync(jsonEncode(ahkamData));
  print('Done second pass. Fixed: $fixedCount');
}

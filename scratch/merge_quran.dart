import 'dart:convert';
import 'dart:io';

void main() async {
  print('Starting local Quran and Tafseer data merge...');
  
  final quranFile = File('scratch/quran-uthmani.json');
  final tafseerFile = File('scratch/ar.muyassar.json');
  final outputFile = File('assets/data/quran_data.json');

  try {
    if (!await quranFile.exists()) {
      print('Error: scratch/quran-uthmani.json does not exist.');
      return;
    }
    if (!await tafseerFile.exists()) {
      print('Error: scratch/ar.muyassar.json does not exist.');
      return;
    }

    print('Reading and parsing Quran Uthmani text...');
    final quranContent = await quranFile.readAsString();
    final Map<String, dynamic> quranJson = json.decode(quranContent);

    print('Reading and parsing Tafseer Al-Muyassar...');
    final tafseerContent = await tafseerFile.readAsString();
    final Map<String, dynamic> tafseerJson = json.decode(tafseerContent);

    print('Merging datasets...');
    final List<dynamic> mergedSurahs = [];
    final List<dynamic> quranSurahs = quranJson['data']['surahs'];
    final List<dynamic> tafseerSurahs = tafseerJson['data']['surahs'];

    for (int i = 0; i < quranSurahs.length; i++) {
      final Map<String, dynamic> quranSurah = quranSurahs[i];
      final Map<String, dynamic> tafseerSurah = tafseerSurahs[i];

      final List<dynamic> mergedAyahs = [];
      final List<dynamic> quranAyahs = quranSurah['ayahs'];
      final List<dynamic> tafseerAyahs = tafseerSurah['ayahs'];

      for (int j = 0; j < quranAyahs.length; j++) {
        final Map<String, dynamic> quranAyah = quranAyahs[j];
        final Map<String, dynamic> tafseerAyah = tafseerAyahs[j];

        // Clean text if it contains byte order marks or raw text artifacts
        String ayahText = quranAyah['text'] ?? '';
        if (ayahText.startsWith('\ufeff')) {
          ayahText = ayahText.substring(1);
        }

        mergedAyahs.add({
          'number': quranAyah['number'],
          'text': ayahText,
          'numberInSurah': quranAyah['numberInSurah'],
          'juz': quranAyah['juz'],
          'hizbQuarter': quranAyah['hizbQuarter'],
          'page': quranAyah['page'],
          'tafseer': tafseerAyah['text'],
        });
      }

      mergedSurahs.add({
        'number': quranSurah['number'],
        'name': quranSurah['name'],
        'englishName': quranSurah['englishName'],
        'revelationType': quranSurah['revelationType'],
        'ayahs': mergedAyahs,
      });
    }

    final outputData = {
      'surahs': mergedSurahs,
    };

    // Ensure assets/data directory exists
    final outputDir = Directory('assets/data');
    if (!outputDir.existsSync()) {
      outputDir.createSync(recursive: true);
    }

    print('Writing to ${outputFile.path}...');
    await outputFile.writeAsString(json.encode(outputData));
    print('Done! Merged Quran data written successfully. File size: ${(await outputFile.length()) / 1024 / 1024} MB');
  } catch (e) {
    print('Error: $e');
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  print('Starting Quran and Tafseer data fetch...');
  
  final quranUrl = Uri.parse('https://api.alquran.cloud/v1/quran/quran-uthmani');
  final tafseerUrl = Uri.parse('https://api.alquran.cloud/v1/quran/ar.muyassar');

  try {
    print('Fetching Quran Uthmani text...');
    final quranResponse = await http.get(quranUrl);
    if (quranResponse.statusCode != 200) {
      throw Exception('Failed to load Quran text: ${quranResponse.statusCode}');
    }
    final Map<String, dynamic> quranJson = json.decode(quranResponse.body);

    print('Fetching Tafseer Al-Muyassar...');
    final tafseerResponse = await http.get(tafseerUrl);
    if (tafseerResponse.statusCode != 200) {
      throw Exception('Failed to load Tafseer: ${tafseerResponse.statusCode}');
    }
    final Map<String, dynamic> tafseerJson = json.decode(tafseerResponse.body);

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

        mergedAyahs.add({
          'number': quranAyah['number'],
          'text': quranAyah['text'],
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
    if (!await outputDir.exists()) {
      await outputDir.create(recursive: true);
    }

    final outputFile = File('assets/data/quran_data.json');
    print('Writing to ${outputFile.path}...');
    await outputFile.writeAsString(json.encode(outputData));
    print('Done! Data size: ${(await outputFile.length()) / 1024 / 1024} MB');
  } catch (e) {
    print('Error: $e');
  }
}

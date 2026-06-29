import 'dart:convert';
import 'dart:io';

void main() {
  final quranStr = File('assets/data/quran_data.json').readAsStringSync();
  final quran = jsonDecode(quranStr);
  print(quran['surahs'][0]['name']);
  print(quran['surahs'][0]['ayahs'][0]);
}

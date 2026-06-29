import 'dart:convert';
import 'dart:io';

void main() {
  final quranStr = File('assets/data/quran_data.json').readAsStringSync();
  final quran = jsonDecode(quranStr);
  
  if (quran is Map) {
     if (quran.containsKey('data') && quran['data'] is Map && quran['data'].containsKey('edition')) {
       print('Edition info: ${quran['data']['edition']}');
     } else {
       print('Keys: ${quran.keys}');
     }
  } else if (quran is List) {
    print('It is a list of length ${quran.length}');
  }
}

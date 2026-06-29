import 'dart:convert';
import 'dart:io';
void main() {
  final d = jsonDecode(File('assets/ahkam_database.json').readAsStringSync());
  final baqarah = d.where((a) => a['surahName'] == 'البقرة').toList();
  for(var a in baqarah) {
     print('${a['ayahNumber']} -> ${a['topic']}');
  }
}

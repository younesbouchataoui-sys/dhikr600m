import 'dart:convert';
import 'dart:io';

void main() {
  final file = File('assets/ahkam_database.json');
  final data = jsonDecode(file.readAsStringSync());
  for(var i=0; i<10; i++) {
    print('$i: ${data[i]['surahName']} - ${data[i]['ayahText']}');
  }
}

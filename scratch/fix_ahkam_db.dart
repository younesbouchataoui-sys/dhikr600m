import 'dart:convert';
import 'dart:io';

void main() {
  final file = File('assets/ahkam_database.json');
  final data = jsonDecode(file.readAsStringSync()) as List<dynamic>;
  
  // Fix Al-Fatiha index 3
  if (data[3]['ayahText'].toString().contains('اهْدِنَا الصِّراطَ الْمُسْتَقِيمَ')) {
    data[3]['surahName'] = 'الفاتحة';
    data[3]['ayahNumber'] = '6'; // Ayah 6 and 7
  }
  
  // Check index 4
  if (data[4]['ayahText'].toString().contains('يُؤْمِنُونَ بِالْغَيْبِ')) {
     data[4]['surahName'] = 'البقرة';
     data[4]['ayahNumber'] = '3';
  }
  if (data[5]['ayahText'].toString().contains('يُقِيمُونَ الصَّلاةَ')) {
     data[5]['surahName'] = 'البقرة';
     data[5]['ayahNumber'] = '3';
  }
  if (data[6]['ayahText'].toString().contains('مِمَّا رَزَقْناهُمْ يُنْفِقُونَ')) {
     data[6]['surahName'] = 'البقرة';
     data[6]['ayahNumber'] = '3';
  }

  file.writeAsStringSync(jsonEncode(data));
  print('Fixed JSON.');
}

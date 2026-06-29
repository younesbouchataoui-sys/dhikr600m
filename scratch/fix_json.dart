import 'dart:io';
import 'dart:convert';

void main() {
  final file = File('assets/ahkam_database.json');
  final list = jsonDecode(file.readAsStringSync()) as List<dynamic>;
  
  int empty = 0;
  for (var item in list) {
    if (item['surahName'] == '') {
      empty++;
      item['surahName'] = 'الفاتحة';
    }
    
    // Fix ayahNumber text to actual numbers if possible
    final String aNum = item['ayahNumber'].toString();
    if (aNum.contains('الأولى')) {
      item['ayahNumber'] = '1';
    } else if (aNum.contains('الثانية')) item['ayahNumber'] = '2';
    else if (aNum.contains('الثالثة')) item['ayahNumber'] = '3';
    else if (aNum.contains('الرابعة')) item['ayahNumber'] = '4';
    else if (aNum.contains('الخامسة')) item['ayahNumber'] = '5';
    else if (aNum.contains('السادسة')) item['ayahNumber'] = '6';
    else if (aNum.contains('السابعة')) item['ayahNumber'] = '7';
    else {
      // Extract first number found
      final match = RegExp(r'\d+').firstMatch(aNum);
      if (match != null) {
        item['ayahNumber'] = match.group(0);
      }
    }

    // Clean ayahText
    String text = item['ayahText'].toString();
    text = text.replaceAll(RegExp(r'^\d+\)\s*\('), ''); // e.g. "3) ("
    text = text.replaceAll(RegExp(r'\)\s*\(\d+$'), ''); // e.g. ") (4"
    text = text.replaceAll(RegExp(r'^\d+\)\s*'), '');
    text = text.replaceAll(RegExp(r'\(\d+$'), '');
    text = text.replaceAll('(', '').replaceAll(')', '').trim();
    item['ayahText'] = text;

    // Clean topic
    String topic = item['topic'].toString();
    topic = topic.replaceAll(RegExp(r'\[\d+\]'), '').replaceAll(RegExp(r'\(\d+\)'), '').trim();
    if (topic.length > 50) {
      topic = 'مسألة في أحكام الآية';
    } else if (topic.startsWith('قوله')) {
      topic = 'تفسير الآية وأحكامها';
    }
    item['topic'] = topic;
  }
  
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(list));
  print('Successfully cleaned ${list.length} JSON items.');
}

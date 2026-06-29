import 'dart:io';
import 'dart:convert';

void main() async {
  final file = File('assets/ahkam_book.txt.txt');
  if (!await file.exists()) {
    print('Error: File not found.');
    return;
  }

  final lines = await file.readAsLines();
  
  final List<Map<String, dynamic>> ahkamList = [];
  
  String currentSurah = '';
  String currentAyahNumber = '';
  String currentAyahText = '';
  String currentTafseerText = '';
  String currentTopic = '';
  List<String> currentFiqhRulings = [];
  List<String> currentUsulRules = [];

  bool inTafseer = false;
  bool inMasala = false;

  final surahRegex = RegExp(r'^سورة (.+)');
  final ayahRegex = RegExp(r'^الآية (.+) ـ قوله تعالى : \((.+)\)');
  final ayahRegex2 = RegExp(r'^الآية (.+) : \((.+)\)');
  final masalaRegex = RegExp(r'^المسألة (.+) ـ (.+)');

  for (int i = 0; i < lines.length; i++) {
    final String line = lines[i].trim();
    if (line.isEmpty) continue;

    // Detect Surah Name
    if (surahRegex.hasMatch(line) && !line.contains('فيها')) {
      final match = surahRegex.firstMatch(line);
      currentSurah = match!.group(1)!.trim();
      print('Processing Surah: $currentSurah');
      continue;
    }

    // Detect Ayah
    if (ayahRegex.hasMatch(line) || ayahRegex2.hasMatch(line)) {
      // Save previous ayah if exists
      if (currentAyahText.isNotEmpty) {
        ahkamList.add({
          "surahName": currentSurah,
          "ayahNumber": currentAyahNumber,
          "topic": currentTopic.isEmpty ? "أحكام الآية" : currentTopic,
          "ayahText": currentAyahText,
          "tafseerReference": "أحكام القرآن لابن العربي",
          "tafseerText": currentTafseerText.trim(),
          "fiqhRulings": currentFiqhRulings.isNotEmpty ? List.from(currentFiqhRulings) : ["مستنبط من النص أعلاه."],
          "usulRules": currentUsulRules.isNotEmpty ? List.from(currentUsulRules) : ["مستنبط من النص أعلاه."],
        });
        
        // Reset for next
        currentAyahText = '';
        currentTafseerText = '';
        currentTopic = '';
        currentFiqhRulings = [];
        currentUsulRules = [];
        inTafseer = true;
        inMasala = false;
      }

      final match = ayahRegex.firstMatch(line) ?? ayahRegex2.firstMatch(line);
      currentAyahNumber = match!.group(1)!.trim();
      currentAyahText = match.group(2)!.trim();
      continue;
    }

    // Detect Masala (Topics/Rulings)
    if (masalaRegex.hasMatch(line)) {
      final match = masalaRegex.firstMatch(line);
      inTafseer = false;
      inMasala = true;
      currentTopic = match!.group(2)!.trim();
      
      // If the topic is a full sentence, treat it as a ruling too
      if (currentTopic.length > 30) {
          currentFiqhRulings.add(currentTopic);
      }
      continue;
    }

    // Append text depending on state
    if (inTafseer && currentAyahText.isNotEmpty) {
      // Avoid appending page numbers and footnotes markers
      if (!RegExp(r'^\[\d+\]').hasMatch(line) && !RegExp(r'^\(\d+\)').hasMatch(line)) {
         currentTafseerText += '$line ';
      }
    } else if (inMasala && currentAyahText.isNotEmpty) {
      // Treat text under Masala as Fiqh rulings if it starts with bullets or specific words, or just add to tafseer
      if (line.startsWith('الأول') || line.startsWith('الثاني') || line.startsWith('الثالث') || line.startsWith('الرابع') || line.startsWith('قال')) {
         currentFiqhRulings.add(line);
      } else {
          // If it's general discussion, add to tafseer
          if (!RegExp(r'^\[\d+\]').hasMatch(line) && !RegExp(r'^\(\d+\)').hasMatch(line)) {
             currentTafseerText += '$line ';
          }
      }
    }
  }

  // Save the last one
  if (currentAyahText.isNotEmpty) {
    ahkamList.add({
      "surahName": currentSurah,
      "ayahNumber": currentAyahNumber,
      "topic": currentTopic.isEmpty ? "أحكام الآية" : currentTopic,
      "ayahText": currentAyahText,
      "tafseerReference": "أحكام القرآن لابن العربي",
      "tafseerText": currentTafseerText.trim(),
      "fiqhRulings": currentFiqhRulings.isNotEmpty ? List.from(currentFiqhRulings) : ["مستنبط من النص أعلاه."],
      "usulRules": currentUsulRules.isNotEmpty ? List.from(currentUsulRules) : ["مستنبط من النص أعلاه."],
    });
  }

  // Output JSON
  final jsonFile = File('assets/ahkam_database.json');
  final String jsonOutput = const JsonEncoder.withIndent('  ').convert(ahkamList);
  await jsonFile.writeAsString(jsonOutput);
  
  print('Successfully processed ${ahkamList.length} Ayahs of Ahkam.');
  print('JSON saved to assets/ahkam_database.json');
}

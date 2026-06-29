import 'dart:convert';
import 'dart:io';

void main() async {
  print('Fetching Tafseer...');
  final request = await HttpClient().getUrl(Uri.parse('https://api.alquran.cloud/v1/quran/ar.muyassar'));
  final response = await request.close();
  if (response.statusCode == 200) {
    final content = await response.transform(utf8.decoder).join();
    File('assets/data/tafseer_data.json').writeAsStringSync(content);
    print('Tafseer downloaded successfully.');
  } else {
    print('Failed to download Tafseer.');
  }

  // Example Azkar fetch from a raw github gist or repo (commonly used one)
  print('Fetching Azkar...');
  try {
     final requestAzkar = await HttpClient().getUrl(Uri.parse('https://raw.githubusercontent.com/osamahack/husn-al-muslim-json/main/husn_al_muslim.json'));
     final responseAzkar = await requestAzkar.close();
     if (responseAzkar.statusCode == 200) {
       final contentAzkar = await responseAzkar.transform(utf8.decoder).join();
       File('assets/data/azkar_data.json').writeAsStringSync(contentAzkar);
       print('Azkar downloaded successfully.');
     } else {
       print('Failed to download Azkar.');
     }
  } catch (e) {
    print('Azkar error: $e');
  }
}

import 'dart:convert';
import 'dart:io';

void main() {
  try {
    final file = File('assets/data/quran_data.json');
    final str = file.readAsStringSync();
    final data = json.decode(str);
    final List surahs = data['data'] != null ? data['data']['surahs'] : data['surahs'];
    print('Surahs loaded successfully: ${surahs.length}');
  } catch (e) {
    print('Error: $e');
  }
}

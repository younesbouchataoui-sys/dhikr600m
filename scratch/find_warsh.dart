import 'dart:convert';
import 'dart:io';

void main() async {
  final url = Uri.parse('http://api.alquran.cloud/v1/edition');
  final request = await HttpClient().getUrl(url);
  final response = await request.close();
  if (response.statusCode == 200) {
    final responseBody = await response.transform(utf8.decoder).join();
    final data = jsonDecode(responseBody);
    final editions = data['data'] as List;
    final warshEditions = editions.where((e) => e['name'].toString().toLowerCase().contains('warsh') || e['englishName'].toString().toLowerCase().contains('warsh')).toList();
    for(var e in warshEditions) {
       print(e['identifier']);
    }
    if (warshEditions.isEmpty) {
       print('No warsh editions found on Alquran.cloud API');
    }
  }
}

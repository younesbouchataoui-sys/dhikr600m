import 'dart:convert';
import 'dart:io';

void main() async {
  final url = Uri.parse('http://api.alquran.cloud/v1/quran/ar.warsh');
  final request = await HttpClient().getUrl(url);
  final response = await request.close();
  print(response.statusCode);
  if (response.statusCode == 200) {
    final responseBody = await response.transform(utf8.decoder).join();
    final data = jsonDecode(responseBody);
    print(data['data']['edition']['name']);
    File('assets/data/quran_warsh_raw.json').writeAsStringSync(responseBody);
    print('Saved to assets/data/quran_warsh_raw.json');
  }
}

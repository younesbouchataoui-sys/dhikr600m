import 'dart:io';

void main() async {
  final url = Uri.parse('https://www.maknoon.com/download/quran/warsh/001.png');
  final request = await HttpClient().headUrl(url);
  final response = await request.close();
  print(response.statusCode);
}

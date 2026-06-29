import 'dart:io';

void main() async {
  final url = Uri.parse('https://cdn.jsdelivr.net/gh/QuranHub/quran-pages-images@main/kfgqpc/warsh/1.jpg');
  final request = await HttpClient().headUrl(url);
  final response = await request.close();
  print(response.statusCode);
}

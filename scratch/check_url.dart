import 'dart:io';

void main() async {
  final url = Uri.parse('https://raw.githubusercontent.com/QuranHub/quran-pages-images/main/quran-images-warsh/001.png');
  final request = await HttpClient().headUrl(url);
  final response = await request.close();
  print(response.statusCode);
}

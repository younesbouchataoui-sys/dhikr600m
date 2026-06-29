import 'dart:io';

void main() async {
  final url = Uri.parse('https://raw.githubusercontent.com/mustafaozhan/Quran-App/master/app/src/main/assets/quran/warsh.json');
  final request = await HttpClient().getUrl(url);
  final response = await request.close();
  print(response.statusCode);
}

import 'dart:io';

void main() async {
  final List<String> urls = [
    'https://raw.githubusercontent.com/maknon/Quran/master/pages-warsh/001.png',
    'https://raw.githubusercontent.com/maknon/Quran/master/pages-warsh/page001.png',
    'https://raw.githubusercontent.com/quran/quran_android/master/app/src/warsh/assets/images/page001.png'
  ];

  for (var url in urls) {
    try {
      final request = await HttpClient().headUrl(Uri.parse(url));
      final response = await request.close();
      print('${response.statusCode} - $url');
    } catch (e) {
      print('Error - $url');
    }
  }
}

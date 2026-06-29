import 'dart:io';

void main() async {
  final List<String> urls = [
    'https://raw.githubusercontent.com/QuranHub/quran-pages-images/main/quran-images-warsh/001.png',
    'https://raw.githubusercontent.com/QuranHub/quran-pages-images/main/warsh/001.png',
    'https://raw.githubusercontent.com/QuranHub/quran-pages-images/main/Warsh/001.png',
    'https://raw.githubusercontent.com/quran/quran_android/master/app/src/warsh/assets/images/001.png',
    'https://cdn.jsdelivr.net/gh/quran/quran_android@master/app/src/warsh/assets/images/page001.png',
    'https://raw.githubusercontent.com/quran/quran.com-images/master/warsh/page001.png',
    'https://raw.githubusercontent.com/mustafaozhan/Quran-App/master/app/src/main/assets/quran-images/warsh/1.png',
    'https://github.com/quran/quran_android/raw/master/app/src/warsh/assets/images/page001.png'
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

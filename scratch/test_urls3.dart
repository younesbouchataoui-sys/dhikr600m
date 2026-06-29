import 'dart:io';

void main() async {
  final List<String> urls = [
    'https://raw.githubusercontent.com/QuranHub/quran-pages-images/main/quran-images-warsh/page001.png',
    'https://raw.githubusercontent.com/QuranHub/quran-pages-images/main/quran-images-warsh/1.png',
    'https://raw.githubusercontent.com/QuranHub/quran-pages-images/master/quran-images-warsh/page001.png',
    'https://cdn.jsdelivr.net/gh/QuranHub/quran-pages-images@main/quran-images-warsh/page001.png'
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

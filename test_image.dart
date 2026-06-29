import 'dart:io';

void main() async {
  final urls = [
    'https://raw.githubusercontent.com/sufone/medina-mushaf/main/1.png',
    'https://raw.githubusercontent.com/sufone/medina-mushaf/main/pages/1.png',
    'https://raw.githubusercontent.com/GovarJabbar/Quran-PNG/main/001.png',
    'https://raw.githubusercontent.com/GovarJabbar/Quran-PNG/master/001.png',
    'https://raw.githubusercontent.com/rnk-22/Quran-Images/main/pages/1.png',
    'https://cdn.qurancdn.com/images/pages/1.png',
    'https://android.quran.com/data/images_1920/width_1080/page001.png',
    'https://everyayah.com/data/images_png/1_1.png', // just to test connection
  ];

  for (var url in urls) {
    try {
      final req = await HttpClient().headUrl(Uri.parse(url));
      final res = await req.close();
      print('URL: $url -> ${res.statusCode}');
    } catch (e) {
      print('URL: $url -> ERROR');
    }
  }
}

import 'dart:io';

void main() async {
  try {
    var url = Uri.parse('https://everyayah.com/data/Alafasy_128kbps/001001.mp3');
    var httpClient = HttpClient();
    var request = await httpClient.getUrl(url);
    var response = await request.close();
    print('Status: ${response.statusCode}');
  } catch (e) {
    print('Error: $e');
  }
}

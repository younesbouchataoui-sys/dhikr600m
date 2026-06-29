import 'dart:io';

void main() async {
  final url = Uri.parse('https://cdn.islamic.network/quran/images/warsh/page001.png');
  final request = await HttpClient().headUrl(url);
  final response = await request.close();
  print(response.statusCode);
  
  final url2 = Uri.parse('https://cdn.islamic.network/quran/images/warsh/1.png');
  final request2 = await HttpClient().headUrl(url2);
  final response2 = await request2.close();
  print(response2.statusCode);
  
  final url3 = Uri.parse('https://api.alquran.cloud/v1/page/1/ar.warsh');
  final request3 = await HttpClient().getUrl(url3);
  final response3 = await request3.close();
  print(response3.statusCode);
}

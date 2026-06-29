import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/quran_model.dart';

abstract class LocalDataSource {
  Future<List<Surah>> getQuran({String riwaya = 'hafs'});
}

class LocalDataSourceImpl implements LocalDataSource {
  @override
  Future<List<Surah>> getQuran({String riwaya = 'hafs'}) async {
    final fileName = riwaya == 'warsh' ? 'quran_warsh.json' : 'quran_data.json';
    final String response = await rootBundle.loadString('assets/data/$fileName');
    final data = await compute(jsonDecode, response);
    final List surahs = data['data'] != null ? data['data']['surahs'] : data['surahs'];
    return surahs.map((json) => Surah.fromJson(json)).toList();
  }
}

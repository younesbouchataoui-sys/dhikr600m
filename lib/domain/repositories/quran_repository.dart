import '../../data/models/quran_model.dart';

abstract class QuranRepository {
  Future<List<Surah>> getQuran({String riwaya = 'hafs'});
}

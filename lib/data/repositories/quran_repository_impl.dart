import '../../domain/repositories/quran_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/quran_model.dart';

class QuranRepositoryImpl implements QuranRepository {
  final LocalDataSource localDataSource;

  QuranRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Surah>> getQuran({String riwaya = 'hafs'}) async {
    return await localDataSource.getQuran(riwaya: riwaya);
  }
}

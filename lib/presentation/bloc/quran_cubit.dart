import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/quran_repository.dart';
import '../../data/models/quran_model.dart';
import '../../data/datasources/database_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class QuranState {}
class QuranInitial extends QuranState {}
class QuranLoading extends QuranState {}
class QuranLoaded extends QuranState {
  final List<Surah> surahs;
  final int lastReadPage;
  final String riwaya; // 'hafs' or 'warsh'

  QuranLoaded(this.surahs, this.lastReadPage, this.riwaya);
}
class QuranError extends QuranState {
  final String message;
  QuranError(this.message);
}

class QuranCubit extends Cubit<QuranState> {
  final QuranRepository repository;

  QuranCubit(this.repository) : super(QuranInitial());

  Future<void> loadData() async {
    emit(QuranLoading());
    try {
      // 1. Initialize SQLite Database & Seed Data (Runs in background during loading state)
      await DatabaseHelper.instance.database;

      // 2. Load Quran Text
      final prefs = await SharedPreferences.getInstance();
      final lastPage = prefs.getInt('last_read_page') ?? 1;
      final riwaya = prefs.getString('riwaya') ?? 'hafs';

      final surahs = await repository.getQuran(riwaya: riwaya);

      emit(QuranLoaded(surahs, lastPage, riwaya));
    } catch (e) {
      emit(QuranError(e.toString()));
    }
  }

  Future<void> saveLastReadPage(int pageNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_read_page', pageNumber);
    
    if (state is QuranLoaded) {
      final currentState = state as QuranLoaded;
      emit(QuranLoaded(currentState.surahs, pageNumber, currentState.riwaya));
    }
  }

  Future<void> changeRiwaya(String riwaya) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('riwaya', riwaya);
    
    emit(QuranLoading());
    try {
      final surahs = await repository.getQuran(riwaya: riwaya);
      final lastPage = prefs.getInt('last_read_page') ?? 1;
      emit(QuranLoaded(surahs, lastPage, riwaya));
    } catch (e) {
      emit(QuranError(e.toString()));
    }
  }
}

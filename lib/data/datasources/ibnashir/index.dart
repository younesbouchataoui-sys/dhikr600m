import '../../models/ibnashir_models.dart';
import 'book_tahara.dart';
import 'book_salah.dart';
import 'book_zakah.dart';
import 'book_siyam.dart';
import 'book_hajj.dart';

final List<IbnAshirBook> ibnashirContent = [
  ...bookTahara,
  ...bookSalah,
  ...bookZakah,
  ...bookSiyam,
  ...bookHajj,
];

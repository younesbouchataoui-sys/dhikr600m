import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static const _databaseName = "DhikrApp_v2.db";
  static const _databaseVersion = 1;

  static const tableTafseer = 'tafseer';
  static const tableAdhkar = 'adhkar';

  // Singleton instance
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create Tafseer Table
    await db.execute('''
      CREATE TABLE $tableTafseer (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        surah_id INTEGER NOT NULL,
        ayah_id INTEGER NOT NULL,
        text TEXT NOT NULL
      )
    ''');
    
    // Create index on Tafseer for instant lookups
    await db.execute('''
      CREATE INDEX idx_tafseer_lookup ON $tableTafseer (surah_id, ayah_id)
    ''');

    // Create Adhkar Table
    await db.execute('''
      CREATE TABLE $tableAdhkar (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        text TEXT NOT NULL,
        count INTEGER NOT NULL,
        reward TEXT
      )
    ''');

    // Seed Tafseer and Adhkar
    await _seedTafseer(db);
    await _seedAdhkar(db);
  }

  Future<void> _seedTafseer(Database db) async {
    try {
      final String response = await rootBundle.loadString('assets/data/tafseer_data.json');
      final data = json.decode(response);
      final List surahs = data['data'] != null ? data['data']['surahs'] : data['surahs'];

      await db.transaction((txn) async {
        final batch = txn.batch();
        for (var surah in surahs) {
          final surahId = surah['number'];
          final List ayahs = surah['ayahs'];
          for (var ayah in ayahs) {
            batch.insert(tableTafseer, {
              'surah_id': surahId,
              'ayah_id': ayah['numberInSurah'] ?? ayah['number'],
              'text': ayah['text'],
            });
          }
        }
        await batch.commit(noResult: true);
      });
      print('Seeded Tafseer successfully.');
    } catch (e) {
      print('Error seeding Tafseer: $e');
    }
  }

  Future<void> _seedAdhkar(Database db) async {
    final List<Map<String, dynamic>> morningAdhkar = [
      {
        'category': 'صباح',
        'text': 'أَعُوذُ بِاللهِ مِنَ الشَّيْطَانِ الرَّجِيمِ: اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ...',
        'count': 1,
        'reward': 'من قالها حين يصبح أجير من الجن حتى يمسي.'
      },
      {
        'category': 'صباح',
        'text': 'بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيمِ: قُلْ هُوَ اللَّهُ أَحَدٌ... قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ... قُلْ أَعُوذُ بِرَبِّ النَّاسِ...',
        'count': 3,
        'reward': 'تكفيه من كل شيء.'
      },
      {
        'category': 'صباح',
        'text': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ...',
        'count': 1,
        'reward': 'سؤال خير هذا اليوم والتعوذ من شره.'
      },
      {
        'category': 'صباح',
        'text': 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ...',
        'count': 1,
        'reward': 'سيد الاستغفار، من قالها موقناً بها ومات دخل الجنة.'
      },
      {
        'category': 'صباح',
        'text': 'رضيت بالله رباً، وبالإسلام ديناً، وبمحمد صلى الله عليه وسلم نبياً.',
        'count': 3,
        'reward': 'كان حقاً على الله أن يرضيه يوم القيامة.'
      },
      {
        'category': 'صباح',
        'text': 'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.',
        'count': 3,
        'reward': 'لم يضره شيء.'
      }
    ];

    final List<Map<String, dynamic>> eveningAdhkar = [
      {
        'category': 'مساء',
        'text': 'أَعُوذُ بِاللهِ مِنَ الشَّيْطَانِ الرَّجِيمِ: اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ...',
        'count': 1,
        'reward': 'من قالها حين يمسي أجير من الجن حتى يصبح.'
      },
      {
        'category': 'مساء',
        'text': 'بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيمِ: قُلْ هُوَ اللَّهُ أَحَدٌ... قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ... قُلْ أَعُوذُ بِرَبِّ النَّاسِ...',
        'count': 3,
        'reward': 'تكفيه من كل شيء.'
      },
      {
        'category': 'مساء',
        'text': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ...',
        'count': 1,
        'reward': 'سؤال خير هذه الليلة والتعوذ من شرها.'
      },
      {
        'category': 'مساء',
        'text': 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ...',
        'count': 1,
        'reward': 'سيد الاستغفار، من قالها موقناً بها ومات دخل الجنة.'
      },
      {
        'category': 'مساء',
        'text': 'رضيت بالله رباً، وبالإسلام ديناً، وبمحمد صلى الله عليه وسلم نبياً.',
        'count': 3,
        'reward': 'كان حقاً على الله أن يرضيه يوم القيامة.'
      },
      {
        'category': 'مساء',
        'text': 'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.',
        'count': 3,
        'reward': 'لم يضره شيء.'
      }
    ];

    final List<Map<String, dynamic>> prayerAdhkar = [
      {
        'category': 'صلاة',
        'text': 'أستغفر الله (ثلاثاً)... اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
        'count': 1,
        'reward': 'تقال دبر كل صلاة مكتوبة.'
      },
      {
        'category': 'صلاة',
        'text': 'سبحان الله.',
        'count': 33,
        'reward': 'التسبيح دبر الصلاة.'
      },
      {
        'category': 'صلاة',
        'text': 'الحمد لله.',
        'count': 33,
        'reward': 'التحميد دبر الصلاة.'
      },
      {
        'category': 'صلاة',
        'text': 'الله أكبر.',
        'count': 33,
        'reward': 'التكبير دبر الصلاة.'
      },
      {
        'category': 'صلاة',
        'text': 'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.',
        'count': 1,
        'reward': 'تمام المائة، غفرت خطاياه وإن كانت مثل زبد البحر.'
      }
    ];

    final List<Map<String, dynamic>> sleepAdhkar = [
      {
        'category': 'نوم',
        'text': 'أَعُوذُ بِاللهِ مِنَ الشَّيْطَانِ الرَّجِيمِ: اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ...',
        'count': 1,
        'reward': 'من قرأها إذا أوى إلى فراشه لم يزل عليه من الله حافظ ولا يقربه شيطان حتى يصبح.'
      },
      {
        'category': 'نوم',
        'text': 'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا...',
        'count': 1,
        'reward': 'تقال عند النوم.'
      },
      {
        'category': 'نوم',
        'text': 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.',
        'count': 3,
        'reward': 'تقال ثلاثاً عند وضع اليد اليمنى تحت الخد الأيمن عند النوم.'
      }
    ];

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (var item in morningAdhkar) {
        batch.insert(tableAdhkar, item);
      }
      for (var item in eveningAdhkar) {
        batch.insert(tableAdhkar, item);
      }
      for (var item in prayerAdhkar) {
        batch.insert(tableAdhkar, item);
      }
      for (var item in sleepAdhkar) {
        batch.insert(tableAdhkar, item);
      }
      await batch.commit(noResult: true);
    });
    print('Seeded Adhkar successfully.');
  }

  // Fetch Tafseer Map for specific Surah and Ayah numbers on a page
  Future<Map<String, String>> getTafseerMap(int surahNumber, List<int> ayahNumbers) async {
    if (ayahNumbers.isEmpty) return {};
    final db = await database;
    
    final queryBuffer = StringBuffer();
    queryBuffer.write('SELECT surah_id, ayah_id, text FROM $tableTafseer WHERE ');
    final List<dynamic> args = [];
    
    for (int i = 0; i < ayahNumbers.length; i++) {
      if (i > 0) queryBuffer.write(' OR ');
      queryBuffer.write('(surah_id = ? AND ayah_id = ?)');
      args.add(surahNumber);
      args.add(ayahNumbers[i]);
    }
    
    final List<Map<String, dynamic>> maps = await db.rawQuery(queryBuffer.toString(), args);
    
    final Map<String, String> result = {};
    for (final row in maps) {
      final key = '${row['surah_id']}_${row['ayah_id']}';
      result[key] = row['text'] as String;
    }
    return result;
  }

  // Fetch Adhkar by category
  Future<List<Map<String, dynamic>>> getAdhkarByCategory(String category) async {
    final db = await database;
    return await db.query(
      tableAdhkar,
      where: 'category = ?',
      whereArgs: [category],
    );
  }

  Future<List<Map<String, dynamic>>> getAllTafseer() async {
    final db = await database;
    return await db.query(tableTafseer);
  }
}

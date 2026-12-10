import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Database SQLite lokal untuk menggantikan penyimpanan JSON besar di
/// SharedPreferences. Menyimpan:
/// - Daftar surah, ayat Al-Qur'an + indeks pencarian (FTS / LIKE)
/// - Tafsir (mendukung berbagai sumber: Kemenag Wajiz & Tafsir as-Sa'di/klasik)
/// - Multi-bookmark ayat Al-Qur'an
/// - Progres hitungan dzikir harian (reset otomatis per tanggal)
/// - Statistik tilawah pribadi & target khatam
/// - Cache jadwal shalat
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'taqwa_v2.db');
    _db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kv_cache (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE surahs (
            number INTEGER PRIMARY KEY,
            name_latin TEXT NOT NULL,
            name_arabic TEXT NOT NULL,
            english_name TEXT NOT NULL,
            translation TEXT NOT NULL,
            revelation_type TEXT NOT NULL,
            ayah_count INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE ayahs (
            surah_number INTEGER NOT NULL,
            ayah_number INTEGER NOT NULL,
            arabic TEXT NOT NULL,
            latin TEXT NOT NULL,
            translation TEXT NOT NULL,
            PRIMARY KEY (surah_number, ayah_number)
          )
        ''');

        await db.execute('''
          CREATE INDEX idx_ayahs_translation ON ayahs (translation)
        ''');

        await db.execute('''
          CREATE TABLE tafsirs (
            surah_number INTEGER NOT NULL,
            ayah_number INTEGER NOT NULL,
            source TEXT NOT NULL,
            text TEXT NOT NULL,
            PRIMARY KEY (surah_number, ayah_number, source)
          )
        ''');

        await db.execute('''
          CREATE TABLE bookmarks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            surah_number INTEGER NOT NULL,
            ayah_number INTEGER NOT NULL,
            surah_name TEXT NOT NULL,
            note TEXT DEFAULT '',
            created_at INTEGER NOT NULL,
            UNIQUE (surah_number, ayah_number)
          )
        ''');

        await db.execute('''
          CREATE TABLE dhikr_progress (
            date_key TEXT NOT NULL,
            dhikr_id INTEGER NOT NULL,
            count INTEGER NOT NULL,
            PRIMARY KEY (date_key, dhikr_id)
          )
        ''');

        await db.execute('''
          CREATE TABLE reading_log (
            date_key TEXT PRIMARY KEY,
            ayahs_read INTEGER NOT NULL DEFAULT 0,
            last_surah INTEGER,
            last_ayah INTEGER
          )
        ''');
      },
    );
    return _db!;
  }

  // ------------------------------------------------------------------ KV Cache
  Future<void> setCache(String key, Object value) async {
    final db = await database;
    await db.insert(
      'kv_cache',
      {
        'key': key,
        'value': jsonEncode(value),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<dynamic> getCache(String key) async {
    final db = await database;
    final rows = await db.query(
      'kv_cache',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    try {
      return jsonDecode(rows.first['value'] as String);
    } catch (_) {
      return null;
    }
  }

  // ------------------------------------------------------------------ Quran
  Future<void> saveSurahs(List<Map<String, Object?>> rows) async {
    final db = await database;
    final batch = db.batch();
    for (final r in rows) {
      batch.insert('surahs', r, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, Object?>>> getSurahs() async {
    final db = await database;
    return db.query('surahs', orderBy: 'number ASC');
  }

  Future<void> saveAyahs(int surahNumber, List<Map<String, Object?>> rows) async {
    final db = await database;
    final batch = db.batch();
    for (final r in rows) {
      batch.insert('ayahs', r, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, Object?>>> getAyahs(int surahNumber) async {
    final db = await database;
    return db.query(
      'ayahs',
      where: 'surah_number = ?',
      whereArgs: [surahNumber],
      orderBy: 'ayah_number ASC',
    );
  }

  /// Pencarian ayat pada seluruh surah yang sudah tersimpan di SQLite lokal.
  Future<List<Map<String, Object?>>> searchAyahs(String query,
      {int limit = 40}) async {
    final q = query.trim();
    if (q.length < 2) return const [];
    final db = await database;
    final like = '%$q%';
    return db.rawQuery(
      '''
      SELECT a.surah_number, a.ayah_number, a.arabic, a.translation, s.name_latin
      FROM ayahs a
      LEFT JOIN surahs s ON s.number = a.surah_number
      WHERE a.translation LIKE ? OR a.latin LIKE ? OR a.arabic LIKE ?
      ORDER BY a.surah_number ASC, a.ayah_number ASC
      LIMIT ?
      ''',
      [like, like, like, limit],
    );
  }

  Future<int> cachedSurahCount() async {
    final db = await database;
    final res = await db
        .rawQuery('SELECT COUNT(DISTINCT surah_number) AS c FROM ayahs');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  // ------------------------------------------------------------------ Tafsir
  Future<void> saveTafsirs(
      int surahNumber, String source, Map<int, String> items) async {
    final db = await database;
    final batch = db.batch();
    items.forEach((ayah, text) {
      batch.insert(
        'tafsirs',
        {
          'surah_number': surahNumber,
          'ayah_number': ayah,
          'source': source,
          'text': text,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
    await batch.commit(noResult: true);
  }

  Future<Map<int, String>> getTafsirs(int surahNumber, String source) async {
    final db = await database;
    final rows = await db.query(
      'tafsirs',
      where: 'surah_number = ? AND source = ?',
      whereArgs: [surahNumber, source],
      orderBy: 'ayah_number ASC',
    );
    return {
      for (final r in rows)
        (r['ayah_number'] as int): (r['text'] as String),
    };
  }

  // --------------------------------------------------------------- Bookmarks
  Future<List<Map<String, Object?>>> getBookmarks() async {
    final db = await database;
    return db.query('bookmarks', orderBy: 'created_at DESC');
  }

  Future<void> upsertBookmark({
    required int surah,
    required int ayah,
    required String surahName,
    String note = '',
  }) async {
    final db = await database;
    await db.insert(
      'bookmarks',
      {
        'surah_number': surah,
        'ayah_number': ayah,
        'surah_name': surahName,
        'note': note,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteBookmark(int surah, int ayah) async {
    final db = await database;
    await db.delete(
      'bookmarks',
      where: 'surah_number = ? AND ayah_number = ?',
      whereArgs: [surah, ayah],
    );
  }

  Future<void> clearBookmarks() async {
    final db = await database;
    await db.delete('bookmarks');
  }

  // ---------------------------------------------------------- Dhikr Progress
  Future<Map<int, int>> getDhikrProgress(String dateKey) async {
    final db = await database;
    final rows = await db.query(
      'dhikr_progress',
      where: 'date_key = ?',
      whereArgs: [dateKey],
    );
    return {
      for (final r in rows) (r['dhikr_id'] as int): (r['count'] as int),
    };
  }

  Future<void> saveDhikrCount(String dateKey, int dhikrId, int count) async {
    final db = await database;
    await db.insert(
      'dhikr_progress',
      {'date_key': dateKey, 'dhikr_id': dhikrId, 'count': count},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> pruneOldDhikrProgress(String keepDateKey) async {
    final db = await database;
    await db.delete(
      'dhikr_progress',
      where: 'date_key != ?',
      whereArgs: [keepDateKey],
    );
  }

  // ------------------------------------------------------------ Reading Log
  Future<int> getTodayAyahsRead(String dateKey) async {
    final db = await database;
    final rows = await db.query(
      'reading_log',
      where: 'date_key = ?',
      whereArgs: [dateKey],
      limit: 1,
    );
    if (rows.isEmpty) return 0;
    return (rows.first['ayahs_read'] as int?) ?? 0;
  }

  Future<int> getTotalAyahsRead() async {
    final db = await database;
    final res = await db.rawQuery('SELECT SUM(ayahs_read) FROM reading_log');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<void> addAyahsRead(
      String dateKey, int delta, int surah, int ayah) async {
    final db = await database;
    final current = await getTodayAyahsRead(dateKey);
    await db.insert(
      'reading_log',
      {
        'date_key': dateKey,
        'ayahs_read': current + delta,
        'last_surah': surah,
        'last_ayah': ayah,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

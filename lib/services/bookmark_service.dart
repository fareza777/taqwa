import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_database.dart';

class QuranBookmark {
  const QuranBookmark({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    this.note = '',
    required this.createdAt,
  });

  final int surahNumber;
  final int ayahNumber;
  final String surahName;
  final String note;
  final int createdAt;
}

/// Multi-bookmark Al-Qur'an tersimpan di SQLite lokal.
/// Menyediakan properti kompatibilitas (`surahNumber`, `ayahNumber`, `surahName`)
/// yang merujuk pada pembatas buku terbaru.
class BookmarkService extends ChangeNotifier {
  static const _legacySurahKey = 'bookmark_surah_number';
  static const _legacyAyahKey = 'bookmark_ayah_number';
  static const _legacyNameKey = 'bookmark_surah_name';

  List<QuranBookmark> _items = const [];

  List<QuranBookmark> get items => _items;
  bool get hasBookmark => _items.isNotEmpty;
  int? get surahNumber => _items.isEmpty ? null : _items.first.surahNumber;
  int? get ayahNumber => _items.isEmpty ? null : _items.first.ayahNumber;
  String? get surahName => _items.isEmpty ? null : _items.first.surahName;

  Future<void> load() async {
    try {
      // Migrasi satu kali dari pembatas buku tunggal versi lama.
      final prefs = await SharedPreferences.getInstance();
      final legacySurah = prefs.getInt(_legacySurahKey);
      final legacyAyah = prefs.getInt(_legacyAyahKey);
      final legacyName = prefs.getString(_legacyNameKey);
      if (legacySurah != null && legacyAyah != null) {
        await AppDatabase.instance.upsertBookmark(
          surah: legacySurah,
          ayah: legacyAyah,
          surahName: legacyName ?? 'Surah $legacySurah',
        );
        await prefs.remove(_legacySurahKey);
        await prefs.remove(_legacyAyahKey);
        await prefs.remove(_legacyNameKey);
      }
      await _reloadFromDb();
    } catch (_) {
      // Fallback aman pada lingkungan test tanpa sqflite native.
      _items = const [];
      notifyListeners();
    }
  }

  Future<void> _reloadFromDb() async {
    final rows = await AppDatabase.instance.getBookmarks();
    _items = rows
        .map((r) => QuranBookmark(
              surahNumber: r['surah_number'] as int,
              ayahNumber: r['ayah_number'] as int,
              surahName: (r['surah_name'] as String?) ?? '',
              note: (r['note'] as String?) ?? '',
              createdAt: (r['created_at'] as int?) ?? 0,
            ))
        .toList(growable: false);
    notifyListeners();
  }

  Future<void> save({
    required int surah,
    required int ayah,
    required String name,
    String note = '',
  }) async {
    await AppDatabase.instance.upsertBookmark(
      surah: surah,
      ayah: ayah,
      surahName: name,
      note: note,
    );
    await _reloadFromDb();
  }

  Future<void> remove(int surah, int ayah) async {
    await AppDatabase.instance.deleteBookmark(surah, ayah);
    await _reloadFromDb();
  }

  Future<void> clear() async {
    await AppDatabase.instance.clearBookmarks();
    await _reloadFromDb();
  }

  bool isSaved(int surah, int ayah) =>
      _items.any((b) => b.surahNumber == surah && b.ayahNumber == ayah);

  bool hasSurahBookmark(int surah) =>
      _items.any((b) => b.surahNumber == surah);
}

final bookmarkService = BookmarkService();

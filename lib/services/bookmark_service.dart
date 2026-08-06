import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pembatas buku Al-Qur'an: menyimpan posisi baca terakhir
/// (surat + ayat) secara permanen, agar bisa dilanjutkan kembali.
class BookmarkService extends ChangeNotifier {
  static const _surahKey = 'bookmark_surah_number';
  static const _ayahKey = 'bookmark_ayah_number';
  static const _nameKey = 'bookmark_surah_name';

  int? surahNumber;
  int? ayahNumber;
  String? surahName;

  bool get hasBookmark => surahNumber != null && ayahNumber != null;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    surahNumber = prefs.getInt(_surahKey);
    ayahNumber = prefs.getInt(_ayahKey);
    surahName = prefs.getString(_nameKey);
    notifyListeners();
  }

  Future<void> save({
    required int surah,
    required int ayah,
    required String name,
  }) async {
    surahNumber = surah;
    ayahNumber = ayah;
    surahName = name;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_surahKey, surah);
    await prefs.setInt(_ayahKey, ayah);
    await prefs.setString(_nameKey, name);
  }

  Future<void> clear() async {
    surahNumber = null;
    ayahNumber = null;
    surahName = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_surahKey);
    await prefs.remove(_ayahKey);
    await prefs.remove(_nameKey);
  }

  bool isSaved(int surah, int ayah) =>
      surahNumber == surah && ayahNumber == ayah;
}

/// Instance global.
final bookmarkService = BookmarkService();

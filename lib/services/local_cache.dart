import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Cache JSON sederhana di SharedPreferences agar data penting
/// (jadwal shalat, Al-Qur'an, tafsir) tetap tersedia saat offline.
class LocalCache {
  LocalCache._();

  static Future<void> write(String key, Object data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cache_$key', jsonEncode(data));
  }

  /// Mengembalikan hasil decode JSON (List/Map) atau null bila tidak ada.
  static Future<dynamic> read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('cache_$key');
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }
}

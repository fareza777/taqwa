import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengatur mode tampilan (terang/gelap/sistem), warna tema, opsi
/// Material You (dynamic color), dan latar hitam pekat OLED.
/// Default: TERANG, agar bacaan ayat Al-Qur'an nyaman dibaca.
/// Pilihan pengguna tersimpan permanen di perangkat.
class ThemeController extends ChangeNotifier {
  static const _modeKey = 'siraj_theme_mode';
  static const _paletteKey = 'siraj_theme_palette';
  static const _dynamicKey = 'siraj_theme_dynamic';
  static const _oledKey = 'siraj_theme_oled';

  ThemeMode mode = ThemeMode.light;
  int paletteIndex = 0;

  /// Warna mengikuti wallpaper (Material You, Android 12+).
  bool dynamicColor = false;

  /// Latar dark mode menjadi hitam pekat (hemat baterai OLED).
  bool oledBlack = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    mode = switch (prefs.getString(_modeKey)) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    paletteIndex = prefs.getInt(_paletteKey) ?? 0;
    dynamicColor = prefs.getBool(_dynamicKey) ?? false;
    oledBlack = prefs.getBool(_oledKey) ?? false;
    notifyListeners();
  }

  Future<void> setMode(ThemeMode m) async {
    mode = m;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, m.name);
  }

  Future<void> setPalette(int index) async {
    paletteIndex = index;
    dynamicColor = false;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_paletteKey, index);
    await prefs.setBool(_dynamicKey, false);
  }

  Future<void> setDynamicColor(bool value) async {
    dynamicColor = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dynamicKey, value);
  }

  Future<void> setOledBlack(bool value) async {
    oledBlack = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_oledKey, value);
  }
}

/// Instance global yang dipakai di seluruh aplikasi.
final themeController = ThemeController();

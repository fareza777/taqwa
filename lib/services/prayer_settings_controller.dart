import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/indonesia_cities.dart';
import '../utils/prayer_calc.dart';

/// Lokasi shalat aktif: bisa berupa kota preset Indonesia ATAU koordinat GPS
/// langsung di lokasi mana pun di dunia.
class PrayerLocation {
  const PrayerLocation({
    required this.name,
    required this.subtitle,
    required this.latitude,
    required this.longitude,
    required this.timezoneOffsetHours,
    this.myQuranId,
    this.isGps = false,
  });

  factory PrayerLocation.fromCity(IndonesiaCity city) => PrayerLocation(
        name: city.name,
        subtitle: city.province,
        latitude: city.latitude,
        longitude: city.longitude,
        timezoneOffsetHours: city.timezoneOffset.toDouble(),
        myQuranId: city.myQuranId,
        isGps: false,
      );

  final String name;
  final String subtitle;
  final double latitude;
  final double longitude;
  final double timezoneOffsetHours;
  final String? myQuranId;
  final bool isGps;

  String get label => '$name, $subtitle';

  String get zoneAbbr {
    final tz = timezoneOffsetHours.round();
    if (tz == 7) return 'WIB';
    if (tz == 8) return 'WITA';
    if (tz == 9) return 'WIT';
    final sign = tz >= 0 ? '+' : '';
    return 'UTC$sign$tz';
  }
}

/// Menyimpan preferensi lokasi (Kota / GPS), metode perhitungan waktu shalat,
/// serta preferensi font & bacaan Al-Qur'an secara permanen.
class PrayerSettingsController extends ChangeNotifier {
  static const _cityKey = 'siraj_selected_city';
  static const _useGpsKey = 'taqwa_use_gps';
  static const _gpsLatKey = 'taqwa_gps_lat';
  static const _gpsLngKey = 'taqwa_gps_lng';
  static const _gpsNameKey = 'taqwa_gps_name';
  static const _methodKey = 'taqwa_calc_method';
  static const _arabicSizeKey = 'taqwa_arabic_size';
  static const _transSizeKey = 'taqwa_trans_size';
  static const _mushafWarmKey = 'taqwa_mushaf_warm';
  static const _dailyTargetKey = 'taqwa_daily_ayah_target';

  PrayerLocation location = PrayerLocation.fromCity(defaultCity);
  PrayerCalcMethod method = PrayerCalcMethod.kemenag;
  double arabicFontSize = 26.0;
  double translationFontSize = 14.5;
  bool mushafWarmPaper = true;
  int dailyAyahTarget = 20;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    method = PrayerCalcMethod.fromId(prefs.getString(_methodKey));
    arabicFontSize = (prefs.getDouble(_arabicSizeKey) ?? 26.0).clamp(20.0, 38.0);
    translationFontSize =
        (prefs.getDouble(_transSizeKey) ?? 14.5).clamp(12.0, 20.0);
    mushafWarmPaper = prefs.getBool(_mushafWarmKey) ?? true;
    dailyAyahTarget = (prefs.getInt(_dailyTargetKey) ?? 20).clamp(5, 200);

    final useGps = prefs.getBool(_useGpsKey) ?? false;
    final lat = prefs.getDouble(_gpsLatKey);
    final lng = prefs.getDouble(_gpsLngKey);
    if (useGps && lat != null && lng != null) {
      final tz = DateTime.now().timeZoneOffset.inMinutes / 60.0;
      location = PrayerLocation(
        name: prefs.getString(_gpsNameKey) ?? 'Lokasi GPS',
        subtitle: '${lat.toStringAsFixed(3)}, ${lng.toStringAsFixed(3)}',
        latitude: lat,
        longitude: lng,
        timezoneOffsetHours: tz,
        isGps: true,
      );
    } else {
      final cityName = prefs.getString(_cityKey);
      if (cityName != null) {
        final match = indonesiaCities.where((c) => c.name == cityName);
        if (match.isNotEmpty) {
          location = PrayerLocation.fromCity(match.first);
        }
      }
    }
    notifyListeners();
  }

  Future<void> setCity(IndonesiaCity city) async {
    location = PrayerLocation.fromCity(city);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useGpsKey, false);
    await prefs.setString(_cityKey, city.name);
  }

  Future<void> setGpsLocation({
    required double latitude,
    required double longitude,
    String label = 'Lokasi GPS Saya',
  }) async {
    final tz = DateTime.now().timeZoneOffset.inMinutes / 60.0;
    location = PrayerLocation(
      name: label,
      subtitle: '${latitude.toStringAsFixed(3)}, ${longitude.toStringAsFixed(3)}',
      latitude: latitude,
      longitude: longitude,
      timezoneOffsetHours: tz,
      isGps: true,
    );
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useGpsKey, true);
    await prefs.setDouble(_gpsLatKey, latitude);
    await prefs.setDouble(_gpsLngKey, longitude);
    await prefs.setString(_gpsNameKey, label);
  }

  Future<void> setMethod(PrayerCalcMethod m) async {
    if (method == m) return;
    method = m;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_methodKey, m.id);
  }

  Future<void> setArabicFontSize(double size) async {
    arabicFontSize = size.clamp(20.0, 38.0);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_arabicSizeKey, arabicFontSize);
  }

  Future<void> setTranslationFontSize(double size) async {
    translationFontSize = size.clamp(12.0, 20.0);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_transSizeKey, translationFontSize);
  }

  Future<void> setMushafWarmPaper(bool value) async {
    mushafWarmPaper = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mushafWarmKey, value);
  }

  Future<void> setDailyAyahTarget(int value) async {
    dailyAyahTarget = value.clamp(5, 200);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dailyTargetKey, dailyAyahTarget);
  }
}

final prayerSettings = PrayerSettingsController();

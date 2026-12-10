import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prayer_times.dart';
import '../utils/hijri_util.dart';
import '../utils/prayer_calc.dart';
import 'app_database.dart';
import 'prayer_settings_controller.dart';

/// Mengambil jadwal shalat secara OFFLINE-FIRST & presisi tinggi:
/// 1. Untuk kota Indonesia + metode Kemenag: mencoba sinkronisasi jadwal resmi
///    Kemenag RI (myQuran API) dan menyimpannya ke SQLite lokal.
/// 2. Bila offline, lokasi GPS bebas di mana saja di dunia, atau metode selain
///    Kemenag (Ummul Qura, MWL, MUIS, Mesir): menghitung langsung 100% offline
///    menggunakan engine astronomi [PrayerCalculator] (0 ms, tidak pernah gagal).
class PrayerService {
  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'User-Agent': 'TaqwaApp/2.0 (Flutter Android)',
  };

  /// Hitung jadwal instan secara offline (untuk tampilan seketika atau
  /// penjadwalan notifikasi 14 hari ke depan tanpa bergantung koneksi).
  PrayerSchedule getOfflineSchedule({
    required PrayerLocation location,
    required DateTime date,
    PrayerCalcMethod? method,
  }) {
    return PrayerCalculator.calculate(
      latitude: location.latitude,
      longitude: location.longitude,
      timezoneOffsetHours: location.timezoneOffsetHours,
      date: date,
      method: method ?? prayerSettings.method,
    );
  }

  /// Jadwal rolling N hari ke depan (lintas batas bulan, 100% offline-safe).
  List<PrayerSchedule> getRollingSchedule({
    required PrayerLocation location,
    required DateTime startDate,
    int days = 14,
    PrayerCalcMethod? method,
  }) {
    final m = method ?? prayerSettings.method;
    return List.generate(days, (i) {
      final d = DateTime(startDate.year, startDate.month, startDate.day + i);
      return PrayerCalculator.calculate(
        latitude: location.latitude,
        longitude: location.longitude,
        timezoneOffsetHours: location.timezoneOffsetHours,
        date: d,
        method: m,
      );
    });
  }

  /// Jadwal harian terbaik: sinkron myQuran Kemenag bila kota preset + metode
  /// Kemenag & online; otomatis jatuh ke cache SQLite atau kalkulasi astronomi
  /// offline sehingga layar tidak pernah buntu/error.
  Future<PrayerSchedule> getSchedule({
    required PrayerLocation location,
    required DateTime date,
    PrayerCalcMethod? method,
  }) async {
    final m = method ?? prayerSettings.method;
    final myQuranId = location.myQuranId;

    // Untuk lokasi GPS bebas atau metode non-Kemenag, langsung pakai engine
    // astronomi lokal (instan & sesuai metode pilihan).
    if (myQuranId == null || location.isGps || m != PrayerCalcMethod.kemenag) {
      return getOfflineSchedule(location: location, date: date, method: m);
    }

    final cacheKey = 'schedule_${myQuranId}_${date.year}_${date.month}_${date.day}';
    try {
      final schedule = await _fromMyQuran(myQuranId, date);
      await AppDatabase.instance.setCache(cacheKey, _toNormalizedMap(schedule));
      return schedule;
    } catch (_) {
      final cached = await AppDatabase.instance.getCache(cacheKey);
      if (cached is Map<String, dynamic>) {
        return _fromCachedMap(cached, date);
      }
      // Fallback mulus ke engine astronomi lokal (tidak pernah melempar error).
      return getOfflineSchedule(location: location, date: date, method: m);
    }
  }

  Future<PrayerSchedule> _fromMyQuran(String myQuranId, DateTime date) async {
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    final uri = Uri.parse(
        'https://api.myquran.com/v2/sholat/jadwal/$myQuranId/${date.year}/$mm/$dd');
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) {
      throw Exception('myQuran gagal (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (body['status'] != true) throw Exception('myQuran status != true');
    final j = body['data']['jadwal'] as Map<String, dynamic>;
    return _scheduleFromMap(j, date, fromCache: false);
  }

  String _hm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Map<String, String> _toNormalizedMap(PrayerSchedule s) => {
        'imsak': _hm(s.imsak),
        'subuh': _hm(s.fajr),
        'terbit': _hm(s.sunrise),
        'dhuha': _hm(s.dhuha),
        'dzuhur': _hm(s.dhuhr),
        'ashar': _hm(s.asr),
        'maghrib': _hm(s.maghrib),
        'isya': _hm(s.isha),
      };

  PrayerSchedule _fromCachedMap(Map<String, dynamic> j, DateTime date) =>
      _scheduleFromMap(j, date, fromCache: true);

  PrayerSchedule _scheduleFromMap(
    Map<String, dynamic> j,
    DateTime date, {
    required bool fromCache,
  }) {
    DateTime t(String key) => _parse(j[key], date);
    return PrayerSchedule(
      imsak: t('imsak'),
      fajr: t('subuh'),
      sunrise: t('terbit'),
      dhuha: t('dhuha'),
      dhuhr: t('dzuhur'),
      asr: t('ashar'),
      maghrib: t('maghrib'),
      isha: t('isya'),
      dateGregorian: date,
      dateHijri: hijriOf(date).label,
      fromCache: fromCache,
      isAstronomical: false,
      sourceLabel: fromCache ? 'Kemenag RI (Tersimpan)' : 'Kemenag RI',
    );
  }

  DateTime _parse(dynamic raw, DateTime date) {
    final s = (raw as String).split(' ')[0];
    final parts = s.split(':');
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }
}

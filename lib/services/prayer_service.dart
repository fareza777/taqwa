import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prayer_times.dart';
import '../data/indonesia_cities.dart';
import '../utils/hijri_util.dart';
import 'local_cache.dart';

/// Mengambil jadwal shalat dengan dua sumber agar akurat & andal:
///  1. myQuran API v2 — jadwal RESMI Kementerian Agama RI (utama).
///  2. Aladhan API metode Kemenag (20) + ihtiyath +2 menit (cadangan).
/// Hasil selalu di-cache; bila perangkat offline, cache terakhir dipakai.
class PrayerService {
  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'User-Agent': 'TaqwaApp/1.4 (Flutter Android)',
  };

  Future<PrayerSchedule> getSchedule({
    required IndonesiaCity city,
    required DateTime date,
  }) async {
    final cacheKey = _dayKey(city, date);
    try {
      final schedule = await _fromMyQuran(city, date);
      await LocalCache.write(cacheKey, _toNormalizedMap(schedule));
      return schedule;
    } catch (_) {
      try {
        final schedule = await _fromAladhan(city, date);
        await LocalCache.write(cacheKey, _toNormalizedMap(schedule));
        return schedule;
      } catch (_) {
        final cached = await LocalCache.read(cacheKey);
        if (cached is Map<String, dynamic>) {
          return _fromCachedMap(cached, date);
        }
        throw Exception('Tidak ada koneksi & belum ada data tersimpan.');
      }
    }
  }

  /// Jadwal sebulan penuh (untuk penjadwalan notifikasi adzan).
  /// Di-cache per kota+bulan agar penjadwalan ulang tetap bisa saat offline.
  Future<List<PrayerSchedule>> getMonthSchedule(
      IndonesiaCity city, int year, int month) async {
    final mm = month.toString().padLeft(2, '0');
    final cacheKey = 'month_${city.myQuranId}_$year$mm';
    try {
      final uri = Uri.parse(
          'https://api.myquran.com/v2/sholat/jadwal/${city.myQuranId}/$year/$mm');
      final res = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) {
        throw Exception('myQuran bulanan gagal (${res.statusCode})');
      }
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (body['status'] != true) throw Exception('myQuran status != true');
      final list = body['data']['jadwal'] as List<dynamic>;
      await LocalCache.write(cacheKey, list);
      return _parseMonth(list, year, month);
    } catch (_) {
      final cached = await LocalCache.read(cacheKey);
      if (cached is List) return _parseMonth(cached, year, month);
      rethrow;
    }
  }

  // ------------------------------------------------- Kemenag RI (myQuran)
  Future<PrayerSchedule> _fromMyQuran(
      IndonesiaCity city, DateTime date) async {
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    final uri = Uri.parse(
        'https://api.myquran.com/v2/sholat/jadwal/${city.myQuranId}/${date.year}/$mm/$dd');
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('myQuran gagal (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (body['status'] != true) throw Exception('myQuran status != true');
    final j = body['data']['jadwal'] as Map<String, dynamic>;
    return _scheduleFromMap(j, date);
  }

  // -------------------------------------- Aladhan (cadangan, metode Kemenag)
  Future<PrayerSchedule> _fromAladhan(
      IndonesiaCity city, DateTime date) async {
    final d = '${date.day.toString().padLeft(2, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.year}';
    // tune = Imsak,Fajr,Sunrise,Dhuhr,Asr,Maghrib,Sunset,Isha,Midnight
    // ihtiyath +2 menit mengikuti kebiasaan jadwal resmi Kemenag.
    final uri = Uri.parse(
      'https://api.aladhan.com/v1/timings/$d'
      '?latitude=${city.latitude}&longitude=${city.longitude}'
      '&method=20&school=0&tune=0,2,2,2,2,2,0,2,0',
    );
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Aladhan gagal (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final timings = body['data']['timings'] as Map<String, dynamic>;

    final fajr = _parse(timings['Fajr'], date);
    final sunrise = _parse(timings['Sunrise'], date);
    return PrayerSchedule(
      imsak: fajr.subtract(const Duration(minutes: 10)),
      fajr: fajr,
      sunrise: sunrise,
      dhuha: sunrise.add(const Duration(minutes: 20)),
      dhuhr: _parse(timings['Dhuhr'], date),
      asr: _parse(timings['Asr'], date),
      maghrib: _parse(timings['Maghrib'], date),
      isha: _parse(timings['Isha'], date),
      dateGregorian: date,
      dateHijri: hijriOf(date).label,
    );
  }

  // ------------------------------------------------------------ cache utils
  String _dayKey(IndonesiaCity city, DateTime date) =>
      'schedule_${city.myQuranId}_${date.year}_${date.month}_${date.day}';

  String _hm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// Format ter-normalisasi (mengikuti kunci myQuran) agar satu parser
  /// bisa dipakai untuk semua sumber.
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

  PrayerSchedule _fromCachedMap(Map<String, dynamic> j, DateTime date) {
    final s = _scheduleFromMap(j, date);
    return PrayerSchedule(
      imsak: s.imsak,
      fajr: s.fajr,
      sunrise: s.sunrise,
      dhuha: s.dhuha,
      dhuhr: s.dhuhr,
      asr: s.asr,
      maghrib: s.maghrib,
      isha: s.isha,
      dateGregorian: date,
      dateHijri: s.dateHijri,
      fromCache: true,
    );
  }

  PrayerSchedule _scheduleFromMap(Map<String, dynamic> j, DateTime date) {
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
    );
  }

  List<PrayerSchedule> _parseMonth(
      List<dynamic> list, int year, int month) {
    final out = <PrayerSchedule>[];
    for (var i = 0; i < list.length; i++) {
      final j = list[i] as Map<String, dynamic>;
      out.add(_scheduleFromMap(j, DateTime(year, month, i + 1)));
    }
    return out;
  }

  DateTime _parse(dynamic raw, DateTime date) {
    final s = (raw as String).split(' ')[0]; // buang "(WIB)" dll
    final parts = s.split(':');
    return date.copyWith(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
      second: 0,
      millisecond: 0,
    );
  }
}

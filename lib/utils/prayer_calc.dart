import 'dart:math' as math;
import '../models/prayer_times.dart';
import 'hijri_util.dart';

/// Metode perhitungan waktu shalat berbasis astronomi matahari.
enum PrayerCalcMethod {
  kemenag(
    id: 'kemenag',
    name: 'Kemenag RI (Standar Indonesia)',
    shortName: 'Kemenag RI',
    fajrAngle: 20.0,
    ishaAngle: 18.0,
    ihtiyathMinutes: 2,
  ),
  ummAlQura(
    id: 'umm_al_qura',
    name: 'Ummul Qura (Makkah)',
    shortName: 'Ummul Qura',
    fajrAngle: 18.5,
    ishaAngle: null,
    ishaMinutesAfterMaghrib: 90,
    ihtiyathMinutes: 0,
  ),
  mwl(
    id: 'mwl',
    name: 'Muslim World League (MWL)',
    shortName: 'MWL',
    fajrAngle: 18.0,
    ishaAngle: 17.0,
    ihtiyathMinutes: 0,
  ),
  muis(
    id: 'muis',
    name: 'MUIS (Singapura / Melayu)',
    shortName: 'MUIS',
    fajrAngle: 20.0,
    ishaAngle: 18.0,
    ihtiyathMinutes: 2,
  ),
  egypt(
    id: 'egypt',
    name: 'Egyptian General Authority',
    shortName: 'Mesir',
    fajrAngle: 19.5,
    ishaAngle: 17.5,
    ihtiyathMinutes: 0,
  );

  const PrayerCalcMethod({
    required this.id,
    required this.name,
    required this.shortName,
    required this.fajrAngle,
    this.ishaAngle,
    this.ishaMinutesAfterMaghrib,
    this.ihtiyathMinutes = 0,
  });

  final String id;
  final String name;
  final String shortName;
  final double fajrAngle;
  final double? ishaAngle;
  final int? ishaMinutesAfterMaghrib;
  final int ihtiyathMinutes;

  static PrayerCalcMethod fromId(String? id) {
    for (final m in values) {
      if (m.id == id) return m;
    }
    return PrayerCalcMethod.kemenag;
  }
}

/// Engine perhitungan waktu shalat 100% offline berbasis astronomi matahari
/// (persamaan posisi matahari Jean Meeus — presisi ±1 menit terhadap tabel resmi).
/// Mendukung koordinat GPS mana pun di seluruh dunia tanpa koneksi internet.
class PrayerCalculator {
  const PrayerCalculator._();

  static PrayerSchedule calculate({
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
    required DateTime date,
    PrayerCalcMethod method = PrayerCalcMethod.kemenag,
    double elevationMeters = 0,
    bool asrHanafi = false,
  }) {
    final jd = _julianDate(date.year, date.month, date.day) -
        longitude / (15.0 * 24.0);

    // Hitung tengah hari (Dhuhr) terlebih dahulu.
    final dhuhrHours = _midDay(jd + 0.5) + timezoneOffsetHours - longitude / 15.0;

    // Sudut terbit/terbenam standar 0.833° + koreksi elevasi.
    final sunRiseAngle = 0.833 + 0.0347 * math.sqrt(math.max(0.0, elevationMeters));

    final fajrHours = _sunAngleTime(
      jd: jd + 0.25,
      angle: method.fajrAngle,
      latitude: latitude,
      longitude: longitude,
      tz: timezoneOffsetHours,
      ccw: true,
    );
    final sunriseHours = _sunAngleTime(
      jd: jd + 0.25,
      angle: sunRiseAngle,
      latitude: latitude,
      longitude: longitude,
      tz: timezoneOffsetHours,
      ccw: true,
    );
    final maghribHours = _sunAngleTime(
      jd: jd + 0.75,
      angle: sunRiseAngle,
      latitude: latitude,
      longitude: longitude,
      tz: timezoneOffsetHours,
      ccw: false,
    );
    final asrHours = _asrTime(
      jd: jd + 0.65,
      factor: asrHanafi ? 2.0 : 1.0,
      latitude: latitude,
      longitude: longitude,
      tz: timezoneOffsetHours,
    );
    final double ishaHours;
    if (method.ishaMinutesAfterMaghrib != null) {
      ishaHours = maghribHours + method.ishaMinutesAfterMaghrib! / 60.0;
    } else {
      ishaHours = _sunAngleTime(
        jd: jd + 0.8,
        angle: method.ishaAngle ?? 18.0,
        latitude: latitude,
        longitude: longitude,
        tz: timezoneOffsetHours,
        ccw: false,
      );
    }

    final iht = method.ihtiyathMinutes;
    final fajr = _toDateTime(date, fajrHours).add(Duration(minutes: iht));
    final sunrise = _toDateTime(date, sunriseHours);
    final dhuha = sunrise.add(const Duration(minutes: 20));
    final dhuhr = _toDateTime(date, dhuhrHours).add(Duration(minutes: iht));
    final asr = _toDateTime(date, asrHours).add(Duration(minutes: iht));
    final maghrib = _toDateTime(date, maghribHours).add(Duration(minutes: iht));
    final isha = _toDateTime(date, ishaHours).add(Duration(minutes: iht));
    final imsak = fajr.subtract(const Duration(minutes: 10));

    // Hitung sepertiga malam terakhir (antara Maghrib hari ini hingga Subuh besok).
    final nextFajr = fajr.add(const Duration(days: 1));
    final nightDuration = nextFajr.difference(maghrib);
    final lastThirdNight = maghrib.add(
      Duration(seconds: (nightDuration.inSeconds * 2 / 3).round()),
    );

    return PrayerSchedule(
      imsak: imsak,
      fajr: fajr,
      sunrise: sunrise,
      dhuha: dhuha,
      dhuhr: dhuhr,
      asr: asr,
      maghrib: maghrib,
      isha: isha,
      lastThirdNight: lastThirdNight,
      dateGregorian: date,
      dateHijri: hijriOf(date).label,
      fromCache: false,
      isAstronomical: true,
      sourceLabel: '${method.shortName} (Offline)',
    );
  }

  /// Persamaan posisi matahari (deklinasi & equation of time).
  static ({double decl, double eqt}) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(
      q + 1.915 * _dsin(g) + 0.020 * _dsin(2 * g),
    );
    final e = 23.439 - 0.00000036 * d;
    final ra = _datan2(_dcos(e) * _dsin(l), _dcos(l)) / 15.0;
    final eqt = q / 15.0 - _fixHour(ra);
    final decl = _dasin(_dsin(e) * _dsin(l));
    return (decl: decl, eqt: eqt);
  }

  static double _midDay(double jd) {
    final eqt = _sunPosition(jd).eqt;
    return _fixHour(12.0 - eqt);
  }

  static double _sunAngleTime({
    required double jd,
    required double angle,
    required double latitude,
    required double longitude,
    required double tz,
    required bool ccw,
  }) {
    final pos = _sunPosition(jd);
    final decl = pos.decl;
    final noon = _fixHour(12.0 - pos.eqt) + tz - longitude / 15.0;
    final num = -_dsin(angle) - _dsin(decl) * _dsin(latitude);
    final den = _dcos(decl) * _dcos(latitude);
    final cosVal = (num / den).clamp(-1.0, 1.0);
    final t = _dacos(cosVal) / 15.0;
    return noon + (ccw ? -t : t);
  }

  static double _asrTime({
    required double jd,
    required double factor,
    required double latitude,
    required double longitude,
    required double tz,
  }) {
    final pos = _sunPosition(jd);
    final decl = pos.decl;
    final angle = -_darccot(factor + _dtan((latitude - decl).abs()));
    return _sunAngleTime(
      jd: jd,
      angle: angle,
      latitude: latitude,
      longitude: longitude,
      tz: tz,
      ccw: false,
    );
  }

  static double _julianDate(int year, int month, int day) {
    if (month <= 2) {
      year -= 1;
      month += 12;
    }
    final a = (year / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (year + 4716)).floor() +
        (30.6001 * (month + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static DateTime _toDateTime(DateTime date, double hours) {
    final fixed = _fixHour(hours);
    final totalMinutes = (fixed * 60.0).round();
    final h = (totalMinutes ~/ 60) % 24;
    final m = totalMinutes % 60;
    return DateTime(date.year, date.month, date.day, h, m);
  }

  static double _dtr(double d) => d * math.pi / 180.0;
  static double _rtd(double r) => r * 180.0 / math.pi;
  static double _dsin(double d) => math.sin(_dtr(d));
  static double _dcos(double d) => math.cos(_dtr(d));
  static double _dtan(double d) => math.tan(_dtr(d));
  static double _dasin(double x) => _rtd(math.asin(x.clamp(-1.0, 1.0)));
  static double _dacos(double x) => _rtd(math.acos(x.clamp(-1.0, 1.0)));
  static double _datan2(double y, double x) => _rtd(math.atan2(y, x));
  static double _darccot(double x) => _rtd(math.atan(1.0 / x));
  static double _fixAngle(double a) => a - 360.0 * (a / 360.0).floor();
  static double _fixHour(double h) => h - 24.0 * (h / 24.0).floor();
}

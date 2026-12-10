import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Rentang waktu terlarang melaksanakan shalat sunnah mutlak (HR. Bukhari & Muslim).
class ForbiddenPrayerWindow {
  const ForbiddenPrayerWindow({
    required this.label,
    required this.start,
    required this.end,
    required this.note,
  });

  final String label;
  final DateTime start;
  final DateTime end;
  final String note;

  bool contains(DateTime now) => !now.isBefore(start) && now.isBefore(end);

  String rangeLabel() =>
      '${DateFormat('HH:mm').format(start)} – ${DateFormat('HH:mm').format(end)}';
}

/// Jadwal shalat satu hari + tanggal Masehi/Hijri + sepertiga malam terakhir
/// + tiga waktu terlarang shalat.
class PrayerSchedule {
  PrayerSchedule({
    required this.imsak,
    required this.fajr,
    required this.sunrise,
    required this.dhuha,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    DateTime? lastThirdNight,
    required this.dateGregorian,
    required this.dateHijri,
    this.fromCache = false,
    this.isAstronomical = false,
    this.sourceLabel = 'Kemenag RI',
  }) : lastThirdNight = lastThirdNight ?? _computeLastThird(maghrib, fajr);

  final DateTime imsak;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuha;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime lastThirdNight;

  final DateTime dateGregorian;

  /// Contoh: "21 Safar 1448"
  final String dateHijri;

  /// true bila data berasal dari cache lokal (perangkat sedang offline).
  final bool fromCache;

  /// true bila dihitung langsung oleh engine astronomi lokal (offline-first).
  final bool isAstronomical;

  /// Label sumber jadwal (mis. "Kemenag RI" atau "Kemenag RI (Offline)").
  final String sourceLabel;

  static DateTime _computeLastThird(DateTime maghrib, DateTime fajr) {
    final nextFajr = fajr.add(const Duration(days: 1));
    final dur = nextFajr.difference(maghrib);
    return maghrib.add(Duration(seconds: (dur.inSeconds * 2 / 3).round()));
  }

  /// Tiga waktu utama yang dilarang melaksanakan shalat sunnah mutlak
  /// (HR. Muslim no. 831, Bukhari no. 586).
  List<ForbiddenPrayerWindow> get forbiddenWindows => [
        ForbiddenPrayerWindow(
          label: 'Terbit Matahari',
          start: sunrise,
          end: sunrise.add(const Duration(minutes: 15)),
          note: 'Saat matahari terbit hingga naik setinggi tombak (±15 menit).',
        ),
        ForbiddenPrayerWindow(
          label: 'Tengah Hari (Istiwa\')',
          start: dhuhr.subtract(const Duration(minutes: 10)),
          end: dhuhr,
          note: 'Saat matahari tepat di zenith hingga tergelincir ke barat (masuk Dzuhur).',
        ),
        ForbiddenPrayerWindow(
          label: 'Menjelang Terbenam',
          start: maghrib.subtract(const Duration(minutes: 15)),
          end: maghrib,
          note: 'Saat matahari menguning menjelang terbenam hingga benar-benar terbenam.',
        ),
      ];

  /// Rentang terlarang yang sedang aktif saat [now], atau null jika tidak ada.
  ForbiddenPrayerWindow? activeForbiddenWindow(DateTime now) {
    for (final w in forbiddenWindows) {
      if (w.contains(now)) return w;
    }
    return null;
  }

  List<PrayerEntry> get entries => [
        PrayerEntry('Imsak', imsak, Icons.bedtime_outlined, isPrayer: false),
        PrayerEntry('Subuh', fajr, Icons.wb_twilight),
        PrayerEntry('Terbit', sunrise, Icons.wb_sunny_outlined, isPrayer: false),
        PrayerEntry('Dhuha', dhuha, Icons.wb_sunny, isPrayer: false),
        PrayerEntry('Dzuhur', dhuhr, Icons.light_mode_outlined),
        PrayerEntry('Ashar', asr, Icons.wb_cloudy_outlined),
        PrayerEntry('Maghrib', maghrib, Icons.nights_stay_outlined),
        PrayerEntry('Isya', isha, Icons.nightlight),
      ];

  /// Shalat berikutnya setelah [now]; null bila seluruh jadwal telah lewat.
  PrayerEntry? nextPrayer(DateTime now) {
    for (final e in entries.where((e) => e.isPrayer)) {
      if (now.isBefore(e.time)) return e;
    }
    return null;
  }

  String formattedGregorian({String locale = 'id_ID'}) {
    final fmt = DateFormat('EEEE, d MMMM yyyy', locale);
    return fmt.format(dateGregorian);
  }

  String formattedLastThird() => DateFormat('HH:mm').format(lastThirdNight);
}

class PrayerEntry {
  const PrayerEntry(this.name, this.time, this.icon, {this.isPrayer = true});
  final String name;
  final DateTime time;
  final IconData icon;
  final bool isPrayer;

  String formattedTime() => DateFormat('HH:mm').format(time);
}

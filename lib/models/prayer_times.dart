import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Jadwal shalat satu hari (sumber resmi Kemenag RI) + tanggal Masehi/Hijri.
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
    required this.dateGregorian,
    required this.dateHijri,
    this.fromCache = false,
  });

  final DateTime imsak;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuha;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  final DateTime dateGregorian;

  /// Contoh: "21 Safar 1448"
  final String dateHijri;

  /// true bila data berasal dari cache lokal (perangkat sedang offline).
  final bool fromCache;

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

  String formattedGregorian() {
    final fmt = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
    return fmt.format(dateGregorian);
  }
}

class PrayerEntry {
  const PrayerEntry(this.name, this.time, this.icon, {this.isPrayer = true});
  final String name;
  final DateTime time;
  final IconData icon;
  final bool isPrayer;

  String formattedTime() => DateFormat('HH:mm').format(time);
}

import 'package:flutter/foundation.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Nama bulan Hijriyah dalam Bahasa Indonesia.
const List<String> hijriMonthsId = [
  'Muharram',
  'Safar',
  'Rabiul Awwal',
  'Rabiul Akhir',
  'Jumadil Awwal',
  'Jumadil Akhir',
  'Rajab',
  'Sya\'ban',
  'Ramadhan',
  'Syawwal',
  'Dzulqaidah',
  'Dzulhijjah',
];

/// Pengontrol koreksi tanggal Hijriyah (-2 s.d. +2 hari) agar pengguna dapat
/// menyelaraskan kalender Ummul Qura dengan hasil rukyatul hilal / sidang itsbat.
class HijriController extends ChangeNotifier {
  static const _offsetKey = 'taqwa_hijri_offset';

  int _offsetDays = 0;
  int get offsetDays => _offsetDays;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _offsetDays = (prefs.getInt(_offsetKey) ?? 0).clamp(-2, 2);
    notifyListeners();
  }

  Future<void> setOffsetDays(int days) async {
    final clamped = days.clamp(-2, 2);
    if (_offsetDays == clamped) return;
    _offsetDays = clamped;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_offsetKey, clamped);
  }
}

final hijriController = HijriController();

/// Tanggal Hijriyah hasil konversi (kalender Ummul Qura + koreksi rukyat).
class HijriDate {
  const HijriDate(this.day, this.month, this.year);

  final int day;
  final int month; // 1-12
  final int year;

  String get monthName => hijriMonthsId[month - 1];

  /// Contoh: "21 Safar 1448"
  String get label => '$day $monthName $year';
}

/// Konversi tanggal Masehi ke Hijriyah dengan menerapkan koreksi hari aktif.
HijriDate hijriOf(DateTime date, {int? overrideOffset}) {
  final offset = overrideOffset ?? hijriController.offsetDays;
  final adjusted = date.add(Duration(days: offset));
  final h = HijriCalendar.fromDate(adjusted);
  return HijriDate(h.hDay, h.hMonth, h.hYear);
}

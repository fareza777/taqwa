import 'package:hijri/hijri_calendar.dart';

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

/// Tanggal Hijriyah hasil konversi (kalender Ummul Qura).
class HijriDate {
  const HijriDate(this.day, this.month, this.year);

  final int day;
  final int month; // 1-12
  final int year;

  String get monthName => hijriMonthsId[month - 1];

  /// Contoh: "21 Safar 1448"
  String get label => '$day $monthName $year';
}

/// Konversi tanggal Masehi ke Hijriyah.
HijriDate hijriOf(DateTime date) {
  final h = HijriCalendar.fromDate(date);
  return HijriDate(h.hDay, h.hMonth, h.hYear);
}

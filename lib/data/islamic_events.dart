import '../utils/hijri_util.dart';

enum IslamicEventType { wajib, sunnah, hariBesar, dilarang }

class IslamicEvent {
  const IslamicEvent(this.name, this.description, this.type);

  final String name;
  final String description;
  final IslamicEventType type;
}

/// Catatan kalender Islam: puasa wajib/sunnah, hari besar, dan hari yang
/// dilarang berpuasa — semua berdasarkan tanggal Hijriyah.
class IslamicEvents {
  /// Acara tetap: (bulanHijri, tanggalHijri) -> acara.
  static const Map<(int, int), IslamicEvent> _fixed = {
    (1, 1): IslamicEvent('Tahun Baru Hijriyah',
        'Awal tahun baru Islam, 1 Muharram.', IslamicEventType.hariBesar),
    (1, 9): IslamicEvent('Puasa Tasu\'a',
        'Puasa sunnah 9 Muharram, mengiringi hari Asyura.', IslamicEventType.sunnah),
    (1, 10): IslamicEvent('Puasa \'Asyura',
        'Puasa sunnah 10 Muharram, menghapus dosa setahun (HR. Muslim).', IslamicEventType.sunnah),
    (3, 12): IslamicEvent('Maulid Nabi ﷺ',
        'Peringatan kelahiran Nabi Muhammad ﷺ.', IslamicEventType.hariBesar),
    (7, 27): IslamicEvent('Isra\' Mi\'raj',
        'Peringatan perjalanan Nabi ﷺ ke Sidratul Muntaha.', IslamicEventType.hariBesar),
    (8, 15): IslamicEvent('Nisfu Sya\'ban',
        'Malam pertengahan Sya\'ban; perbanyak doa dan amal saleh.', IslamicEventType.hariBesar),
    (9, 1): IslamicEvent('Awal Ramadhan',
        'Puasa wajib sebulan penuh dimulai.', IslamicEventType.wajib),
    (9, 17): IslamicEvent('Nuzulul Qur\'an',
        'Peringatan turunnya Al-Qur\'an.', IslamicEventType.hariBesar),
    (10, 1): IslamicEvent('Idul Fitri',
        'Hari raya; dilarang berpuasa.', IslamicEventType.hariBesar),
    (12, 1): IslamicEvent('10 Hari Awal Dzulhijjah',
        'Hari-hari terbaik untuk beramal; puasa sunnah 1-9 Dzulhijjah.', IslamicEventType.sunnah),
    (12, 8): IslamicEvent('Puasa Tarwiyah',
        'Puasa sunnah 8 Dzulhijjah.', IslamicEventType.sunnah),
    (12, 9): IslamicEvent('Puasa Arafah',
        'Puasa sunnah 9 Dzulhijjah, menghapus dosa dua tahun (HR. Muslim).', IslamicEventType.sunnah),
    (12, 10): IslamicEvent('Idul Adha',
        'Hari raya kurban; dilarang berpuasa.', IslamicEventType.hariBesar),
    (12, 11): IslamicEvent('Hari Tasyrik',
        'Dilarang berpuasa (11-13 Dzulhijjah).', IslamicEventType.dilarang),
    (12, 12): IslamicEvent('Hari Tasyrik',
        'Dilarang berpuasa (11-13 Dzulhijjah).', IslamicEventType.dilarang),
    (12, 13): IslamicEvent('Hari Tasyrik',
        'Dilarang berpuasa (11-13 Dzulhijjah).', IslamicEventType.dilarang),
  };

  /// Semua catatan untuk satu tanggal Masehi.
  static List<IslamicEvent> forDate(DateTime date) {
    final h = hijriOf(date);
    final events = <IslamicEvent>[];

    final fixed = _fixed[(h.month, h.day)];
    if (fixed != null) events.add(fixed);

    // Puasa Ayyamul Bidh: tanggal 13-15 setiap bulan Hijriyah,
    // kecuali 13 Dzulhijjah (bertepatan dengan Hari Tasyrik).
    if (h.day >= 13 && h.day <= 15 && !(h.month == 12 && h.day == 13)) {
      events.add(IslamicEvent(
        'Puasa Ayyamul Bidh',
        'Puasa sunnah "hari putih", tanggal ${h.day} ${h.monthName}.',
        IslamicEventType.sunnah,
      ));
    }

    // Puasa sunnah Senin & Kamis (tidak berlaku pada hari yang dilarang).
    if (date.weekday == DateTime.monday || date.weekday == DateTime.thursday) {
      final forbidden = events.any((e) => e.type == IslamicEventType.dilarang) ||
          (h.month == 10 && h.day == 1) ||
          (h.month == 12 && h.day >= 10 && h.day <= 13);
      if (!forbidden) {
        events.add(IslamicEvent(
          'Puasa Sunnah ${date.weekday == DateTime.monday ? 'Senin' : 'Kamis'}',
          'Puasa sunnah mingguan.',
          IslamicEventType.sunnah,
        ));
      }
    }

    return events;
  }

  /// Apakah tanggal ini berada di bulan Ramadhan.
  static bool isRamadhan(DateTime date) => hijriOf(date).month == 9;
}

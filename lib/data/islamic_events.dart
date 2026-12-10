import '../utils/hijri_util.dart';

enum IslamicEventType { wajib, sunnah, hariRaya, dilarang }

class IslamicEvent {
  const IslamicEvent(
    this.name,
    this.description,
    this.type, {
    this.source,
  });

  final String name;
  final String description;
  final IslamicEventType type;
  final String? source;
}

/// Catatan kalender Islam sesuai Al-Qur'an dan as-Sunnah yang sahih
/// (Manhaj Salaf): puasa wajib/sunnah, dua hari raya syar'i (Idul Fitri &
/// Idul Adha), serta hari-hari yang dilarang berpuasa.
/// Tidak memuat perayaan yang tidak memiliki dasar dalil sahih.
class IslamicEvents {
  /// Acara tetap berdasarkan (bulanHijri, tanggalHijri).
  static const Map<(int, int), IslamicEvent> _fixed = {
    (1, 9): IslamicEvent(
      'Puasa Tasu\'a',
      'Puasa sunnah 9 Muharram, mengiringi puasa \'Asyura untuk menyelisihi ahli kitab.',
      IslamicEventType.sunnah,
      source: 'HR. Muslim no. 1134',
    ),
    (1, 10): IslamicEvent(
      'Puasa \'Asyura',
      'Puasa sunnah 10 Muharram; menghapus dosa setahun yang lalu.',
      IslamicEventType.sunnah,
      source: 'HR. Muslim no. 1162',
    ),
    (9, 1): IslamicEvent(
      'Awal Ramadhan',
      'Kewajiban puasa Ramadhan sebulan penuh dimulai.',
      IslamicEventType.wajib,
      source: 'QS. Al-Baqarah: 183-185',
    ),
    (10, 1): IslamicEvent(
      'Idul Fitri',
      'Hari raya umat Islam; haram berpuasa pada hari ini.',
      IslamicEventType.hariRaya,
      source: 'HR. Bukhari no. 1990, Muslim no. 1137',
    ),
    (12, 1): IslamicEvent(
      'Awal 10 Hari Dzulhijjah',
      'Hari-hari paling utama untuk beramal saleh (puasa 1–9 Dzulhijjah, dzikir, sedekah).',
      IslamicEventType.sunnah,
      source: 'HR. Bukhari no. 969',
    ),
    (12, 9): IslamicEvent(
      'Puasa Arafah',
      'Puasa sunnah 9 Dzulhijjah bagi yang tidak berhaji; menghapus dosa setahun lalu dan setahun mendatang.',
      IslamicEventType.sunnah,
      source: 'HR. Muslim no. 1162',
    ),
    (12, 10): IslamicEvent(
      'Idul Adha',
      'Hari raya kurban (Yaumun Nahr); haram berpuasa pada hari ini.',
      IslamicEventType.hariRaya,
      source: 'HR. Bukhari no. 1990, Muslim no. 1137',
    ),
    (12, 11): IslamicEvent(
      'Hari Tasyrik (11 Dzulhijjah)',
      'Hari makan, minum, dan berdzikir mengingat Allah; dilarang berpuasa.',
      IslamicEventType.dilarang,
      source: 'HR. Muslim no. 1141',
    ),
    (12, 12): IslamicEvent(
      'Hari Tasyrik (12 Dzulhijjah)',
      'Hari makan, minum, dan berdzikir mengingat Allah; dilarang berpuasa.',
      IslamicEventType.dilarang,
      source: 'HR. Muslim no. 1141',
    ),
    (12, 13): IslamicEvent(
      'Hari Tasyrik (13 Dzulhijjah)',
      'Hari makan, minum, dan berdzikir mengingat Allah; dilarang berpuasa.',
      IslamicEventType.dilarang,
      source: 'HR. Muslim no. 1141',
    ),
  };

  /// Semua catatan syar'i untuk satu tanggal Masehi.
  static List<IslamicEvent> forDate(DateTime date) {
    final h = hijriOf(date);
    final events = <IslamicEvent>[];

    final fixed = _fixed[(h.month, h.day)];
    if (fixed != null) events.add(fixed);

    // 10 Malam Terakhir Ramadhan (mencari Lailatul Qadar & i'tikaf).
    if (h.month == 9 && h.day == 21) {
      events.add(const IslamicEvent(
        '10 Malam Terakhir Ramadhan',
        'Disunnahkan bersungguh-sungguh beribadah, i\'tikaf, dan mencari Lailatul Qadar pada malam-malam ganjil.',
        IslamicEventType.sunnah,
        source: 'HR. Bukhari no. 2017 & 2024',
      ));
    }

    // Puasa 6 hari Syawal (penanda mulai 2 Syawal).
    if (h.month == 10 && h.day == 2) {
      events.add(const IslamicEvent(
        'Puasa 6 Hari Syawal',
        'Barangsiapa berpuasa Ramadhan lalu diikuti 6 hari di bulan Syawal, seperti berpuasa setahun penuh.',
        IslamicEventType.sunnah,
        source: 'HR. Muslim no. 1164',
      ));
    }

    // Puasa Ayyamul Bidh: 13–15 setiap bulan Hijriyah,
    // kecuali 13 Dzulhijjah (Hari Tasyrik) dan bulan Ramadhan (sudah puasa wajib).
    if (h.day >= 13 &&
        h.day <= 15 &&
        h.month != 9 &&
        !(h.month == 12 && h.day == 13)) {
      events.add(IslamicEvent(
        'Puasa Ayyamul Bidh',
        'Puasa sunnah tiga hari setiap bulan Hijriyah (${h.day} ${h.monthName}).',
        IslamicEventType.sunnah,
        source: 'HR. Tirmidzi no. 761, Nasa\'i no. 2434 (hasan)',
      ));
    }

    // Puasa sunnah Senin & Kamis (tidak berlaku pada Ramadhan atau hari terlarang).
    if (date.weekday == DateTime.monday || date.weekday == DateTime.thursday) {
      final forbidden = events.any((e) =>
              e.type == IslamicEventType.dilarang ||
              e.type == IslamicEventType.hariRaya) ||
          h.month == 9 ||
          (h.month == 10 && h.day == 1) ||
          (h.month == 12 && h.day >= 10 && h.day <= 13);
      if (!forbidden) {
        events.add(IslamicEvent(
          'Puasa Sunnah ${date.weekday == DateTime.monday ? 'Senin' : 'Kamis'}',
          'Amalan diangkat kepada Allah pada hari Senin dan Kamis.',
          IslamicEventType.sunnah,
          source: 'HR. Tirmidzi no. 747 (hasan sahih)',
        ));
      }
    }

    return events;
  }

  /// Apakah tanggal ini berada di bulan Ramadhan.
  static bool isRamadhan(DateTime date) => hijriOf(date).month == 9;

  /// Apakah tanggal ini berada di 10 hari terakhir Ramadhan.
  static bool isLastTenRamadhan(DateTime date) {
    final h = hijriOf(date);
    return h.month == 9 && h.day >= 21;
  }

  /// Apakah tanggal ini hari Jumat (hari raya pekanan muslimin).
  static bool isFriday(DateTime date) => date.weekday == DateTime.friday;
}

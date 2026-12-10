/// Metadata statis Al-Qur'an: daftar 30 Juz, 15 Ayat Sajdah, dan daftar Qari
/// Ahlussunnah (tilawah murni tanpa musik).
class JuzEntry {
  const JuzEntry({
    required this.number,
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    required this.arabicStart,
  });

  final int number;
  final int surahNumber;
  final int ayahNumber;
  final String surahName;
  final String arabicStart;
}

class QariOption {
  const QariOption({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.everyAyahFolder,
  });

  final String id;
  final String name;
  final String subtitle;
  final String everyAyahFolder;

  String ayahAudioUrl(int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$everyAyahFolder/$s$a.mp3';
  }
}

/// Pilihan Qari Ahlussunnah (murni suara tilawah, tanpa musik).
const List<QariOption> qariOptions = [
  QariOption(
    id: 'alafasy',
    name: 'Syaikh Misyari Rasyid al-Afasy',
    subtitle: 'Murattal jernih & populer',
    everyAyahFolder: 'Alafasy_128kbps',
  ),
  QariOption(
    id: 'sudais',
    name: 'Syaikh Abdurrahman as-Sudais',
    subtitle: 'Imam Masjidil Haram, Makkah',
    everyAyahFolder: 'Abdurrahmaan_As-Sudais_192kbps',
  ),
  QariOption(
    id: 'husary',
    name: 'Syaikh Mahmud Khalil al-Hushari',
    subtitle: 'Tartil presisi, ideal untuk tahsin & hafalan',
    everyAyahFolder: 'Husary_128kbps',
  ),
  QariOption(
    id: 'ghamidi',
    name: 'Syaikh Sa\'ad al-Ghamidi',
    subtitle: 'Tenang & ringan (hemat kuota)',
    everyAyahFolder: 'Ghamadi_40kbps',
  ),
  QariOption(
    id: 'juhany',
    name: 'Syaikh Abdullah al-Juhany',
    subtitle: 'Imam Masjidil Haram, Makkah',
    everyAyahFolder: 'Abdullaah_3awwaad_Al-Juhaynee_128kbps',
  ),
];

/// 15 Ayat Sajdah dalam Al-Qur'an (disunnahkan sujud tilawah saat membacanya).
const Set<(int, int)> sajdahAyahs = {
  (7, 206),
  (13, 15),
  (16, 50),
  (17, 109),
  (19, 58),
  (22, 18),
  (22, 77),
  (25, 60),
  (27, 26),
  (32, 15),
  (38, 24),
  (41, 38),
  (53, 62),
  (84, 21),
  (96, 19),
};

bool isSajdahAyah(int surah, int ayah) => sajdahAyahs.contains((surah, ayah));

/// Daftar 30 Juz Al-Qur'an (standar Mushaf Madinah).
const List<JuzEntry> quranJuzList = [
  JuzEntry(number: 1, surahNumber: 1, ayahNumber: 1, surahName: 'Al-Fatihah', arabicStart: 'الم'),
  JuzEntry(number: 2, surahNumber: 2, ayahNumber: 142, surahName: 'Al-Baqarah', arabicStart: 'سَيَقُولُ'),
  JuzEntry(number: 3, surahNumber: 2, ayahNumber: 253, surahName: 'Al-Baqarah', arabicStart: 'تِلْكَ الرُّسُلُ'),
  JuzEntry(number: 4, surahNumber: 3, ayahNumber: 93, surahName: 'Ali \'Imran', arabicStart: 'لَنْ تَنَالُوا'),
  JuzEntry(number: 5, surahNumber: 4, ayahNumber: 24, surahName: 'An-Nisa\'', arabicStart: 'وَالْمُحْصَنَاتُ'),
  JuzEntry(number: 6, surahNumber: 4, ayahNumber: 148, surahName: 'An-Nisa\'', arabicStart: 'لَا يُحِبُّ اللَّهُ'),
  JuzEntry(number: 7, surahNumber: 5, ayahNumber: 82, surahName: 'Al-Ma\'idah', arabicStart: 'وَإِذَا سَمِعُوا'),
  JuzEntry(number: 8, surahNumber: 6, ayahNumber: 111, surahName: 'Al-An\'am', arabicStart: 'وَلَوْ أَنَّنَا'),
  JuzEntry(number: 9, surahNumber: 7, ayahNumber: 88, surahName: 'Al-A\'raf', arabicStart: 'قَالَ الْمَلَأُ'),
  JuzEntry(number: 10, surahNumber: 8, ayahNumber: 41, surahName: 'Al-Anfal', arabicStart: 'وَاعْلَمُوا'),
  JuzEntry(number: 11, surahNumber: 9, ayahNumber: 93, surahName: 'At-Taubah', arabicStart: 'يَعْتَذِرُونَ'),
  JuzEntry(number: 12, surahNumber: 11, ayahNumber: 6, surahName: 'Hud', arabicStart: 'وَمَا مِنْ دَابَّةٍ'),
  JuzEntry(number: 13, surahNumber: 12, ayahNumber: 53, surahName: 'Yusuf', arabicStart: 'وَمَا أُبَرِّئُ'),
  JuzEntry(number: 14, surahNumber: 15, ayahNumber: 1, surahName: 'Al-Hijr', arabicStart: 'رُبَمَا'),
  JuzEntry(number: 15, surahNumber: 17, ayahNumber: 1, surahName: 'Al-Isra\'', arabicStart: 'سُبْحَانَ الَّذِي'),
  JuzEntry(number: 16, surahNumber: 18, ayahNumber: 75, surahName: 'Al-Kahfi', arabicStart: 'قَالَ أَلَمْ'),
  JuzEntry(number: 17, surahNumber: 21, ayahNumber: 1, surahName: 'Al-Anbiya\'', arabicStart: 'اقْتَرَبَ'),
  JuzEntry(number: 18, surahNumber: 23, ayahNumber: 1, surahName: 'Al-Mu\'minun', arabicStart: 'قَدْ أَفْلَحَ'),
  JuzEntry(number: 19, surahNumber: 25, ayahNumber: 21, surahName: 'Al-Furqan', arabicStart: 'وَقَالَ الَّذِينَ'),
  JuzEntry(number: 20, surahNumber: 27, ayahNumber: 56, surahName: 'An-Naml', arabicStart: 'أَمَّنْ خَلَقَ'),
  JuzEntry(number: 21, surahNumber: 29, ayahNumber: 46, surahName: 'Al-\'Ankabut', arabicStart: 'اتْلُ مَا أُوحِيَ'),
  JuzEntry(number: 22, surahNumber: 33, ayahNumber: 31, surahName: 'Al-Ahzab', arabicStart: 'وَمَنْ يَقْنُتْ'),
  JuzEntry(number: 23, surahNumber: 36, ayahNumber: 28, surahName: 'Yasin', arabicStart: 'وَمَا لِيَ'),
  JuzEntry(number: 24, surahNumber: 39, ayahNumber: 32, surahName: 'Az-Zumar', arabicStart: 'فَمَنْ أَظْلَمُ'),
  JuzEntry(number: 25, surahNumber: 41, ayahNumber: 47, surahName: 'Fushshilat', arabicStart: 'إِلَيْهِ يُرَدُّ'),
  JuzEntry(number: 26, surahNumber: 46, ayahNumber: 1, surahName: 'Al-Ahqaf', arabicStart: 'حم'),
  JuzEntry(number: 27, surahNumber: 51, ayahNumber: 31, surahName: 'Adz-Dzariyat', arabicStart: 'قَالَ فَمَا خَطْبُكُمْ'),
  JuzEntry(number: 28, surahNumber: 58, ayahNumber: 1, surahName: 'Al-Mujadalah', arabicStart: 'قَدْ سَمِعَ اللَّهُ'),
  JuzEntry(number: 29, surahNumber: 67, ayahNumber: 1, surahName: 'Al-Mulk', arabicStart: 'تَبَارَكَ الَّذِي'),
  JuzEntry(number: 30, surahNumber: 78, ayahNumber: 1, surahName: 'An-Naba\'', arabicStart: 'عَمَّ'),
];

const int totalQuranAyahs = 6236;

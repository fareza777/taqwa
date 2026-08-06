import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sistem bahasa ringan untuk Taqwa (Indonesia / English).
/// Konten ibadah (Al-Qur'an, dzikir) tetap dalam Bahasa Indonesia;
/// yang dilokalkan adalah antarmuka aplikasi.
class L10n extends ChangeNotifier {
  static const _key = 'siraj_language';

  String _code = 'id';
  String get code => _code;
  bool get isEnglish => _code == 'en';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _code = prefs.getString(_key) ?? 'id';
    notifyListeners();
  }

  Future<void> setCode(String code) async {
    if (_code == code) return;
    _code = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }

  /// Terjemahan untuk [key]; jatuh ke Indonesia bila tidak ada.
  String t(String key) =>
      _strings[_code]?[key] ?? _strings['id']?[key] ?? key;
}

/// Instance global.
final l10n = L10n();

const Map<String, Map<String, String>> _strings = {
  'id': {
    'appTagline': 'Cahaya untuk setiap waktu ibadahmu',
    'retry': 'Coba Lagi',
    // Navigasi
    'navPrayer': 'Shalat',
    'navQibla': 'Kiblat',
    'navQuran': 'Qur\'an',
    'navDhikr': 'Dzikir',
    'navSettings': 'Atur',
    // Header halaman
    'titlePrayer': 'Waktu Shalat',
    'prayerSubtitle': 'Jadwal resmi Kemenag RI',
    'titleQibla': 'Arah Kiblat',
    'qiblaSubtitle':
        'Arahkan ponsel hingga penanda Ka\'bah tepat di bawah jarum',
    'titleQuran': 'Al-Qur\'an',
    'quranSubtitle': '114 Surat • Arab, Latin & Terjemah Indonesia',
    'titleDhikr': 'Dzikir Pagi & Petang',
    'dhikrSubtitle': 'Amalan harian lengkap sesuai sunnah Nabi ﷺ',
    'titleSettings': 'Pengaturan',
    'settingsSubtitle': 'Sesuaikan tampilan Taqwa sesuai selera Anda',
    // Halaman shalat
    'selectCity': 'Pilih Kota',
    'cityZoneNote': 'WIB/WITA/WIT sesuai zona kota',
    'scheduleToday': 'Jadwal Hari Ini',
    'calendarEntryTitle': 'Kalender Hijriyah & Masehi',
    'calendarEntrySubtitle':
        'Puasa Ayyamul Bidh, hari besar Islam & catatan lainnya',
    'imsakNote': 'Batas awal makan sahur',
    'sunriseNote': 'Matahari terbit',
    'dhuhaNote': 'Awal shalat sunnah Dhuha',
    'notPrayerTime': 'Bukan waktu shalat',
    'loadFailed': 'Gagal memuat jadwal',
    'checkConnection': 'Periksa koneksi internet Anda lalu coba lagi.',
    'noSurahFound': 'Surat tidak ditemukan.',
    // Detail surah
    'readMode': 'Mode Baca',
    'fullMode': 'Lengkap',
    'tafsir': 'Tafsir',
    'tafsirSource':
        'Tafsir Wajiz Kemenag RI — merujuk tafsir klasik (ath-Thabari, Ibn Katsir, al-Baghawi).',
    'tafsirLoading': 'Memuat tafsir...',
    'tafsirFailed': 'Tafsir gagal dimuat. Coba lagi.',
    'finishedSurah': 'Selesai membaca',
    'nextSurah': 'Surah Berikutnya',
    'prevSurah': 'Sebelumnya',
    'ayahLoadFailed': 'Gagal memuat ayat',
    'bookmarkRemoved': 'Pembatas buku dihapus.',
    'bookmarkSavedPrefix': 'Pembatas buku:',
    // Sifat Shalat Nabi
    'sifatEntryTitle': 'Sifat Shalat Nabi ﷺ',
    'sifatEntrySubtitle': 'Gerakan & bacaan sesuai sunnah',
    'sifatTitle': 'Sifat Shalat Nabi ﷺ',
    'sifatSubtitle':
        '"Shalluu kama ra\'aytumuuni ushalli" (HR. al-Bukhari)',
    'sifatRecitation': 'Bacaan',
    'sifatSource':
        'Disarikan dari Sifat Shalat Nabi karya Syaikh al-Albani dan panduan para ulama ahlussunnah.',
    // Al-Qur'an
    'searchSurah': 'Cari surah...',
    'bookmarkSection': 'PEMBATAS BUKU',
    'continueLabel': 'Lanjutkan',
    // Dzikir
    'tabMorning': 'Pagi',
    'tabEvening': 'Petang',
    // Pengaturan
    'secAppearance': 'MODE TAMPILAN',
    'modeLight': 'Terang',
    'modeDark': 'Gelap',
    'modeSystem': 'Sistem',
    'secPalette': 'WARNA TEMA',
    'secLanguage': 'BAHASA',
    'secBookmark': 'PEMBATAS BUKU',
    'bookmarkEmpty': 'Belum ada pembatas buku',
    'bookmarkEmptyDesc': 'Tandai ayat saat membaca Al-Qur\'an',
    'bookmarkSaved': 'Tersimpan otomatis di perangkat',
    'verse': 'Ayat',
    'delete': 'Hapus',
    'secAbout': 'TENTANG',
    'aboutDesc':
        'Waktu Shalat, Al-Qur\'an, Kiblat, Dzikir & Kalender Hijriyah untuk Indonesia.\n'
        'Jadwal shalat: data resmi Kemenag RI (myQuran API).\n'
        'Al-Qur\'an: EQuran.id & AlQuran Cloud.',
    'rateTitle': 'Beri Nilai Taqwa',
    'rateSubtitle':
        'Suka dengan Taqwa? Dukung kami dengan bintang 5 di Play Store',
    'rateDialogTitle': 'Suka dengan Taqwa?',
    'rateDialogDesc': 'Penilaianmu sangat berarti bagi kami.',
    'rateSubmit': 'Kirim',
    'rateLater': 'Nanti',
    'rateThanks': 'Jazakumullah khairan atas dukungannya!',
    // Mode & cache
    'mushafMode': 'Mushaf',
    'offlineData': 'Data offline (tersimpan di perangkat)',
    // Notifikasi adzan
    'secAdhan': 'NOTIFIKASI & ADZAN',
    'adhanEnable': 'Pengingat Waktu Shalat',
    'adhanEnableDesc': 'Adzan berbunyi di setiap waktu shalat',
    'adhanSound': 'Suara Adzan',
    'adhanFull': 'Adzan Penuh',
    'adhanFullDesc': 'Panggilan adzan lengkap',
    'adhanTakbir': 'Takbir Saja',
    'adhanTakbirDesc': 'Allahu Akbar 2x pembuka adzan',
    'adhanNote':
        'Jadwal notifikasi diisi sebulan penuh dan diperbarui otomatis. Suara adzan memakai volume alarm. Suara: rekaman CC0 dari Wikimedia Commons.',
    'adhanTest': 'Coba Suara',
    'exactAlarmOn': 'Alarm presisi aktif — adzan berbunyi tepat waktu',
    'exactAlarmOff':
        'Alarm presisi nonaktif — notifikasi bisa telat. Ketuk untuk mengaktifkan.',
    'exactAlarmEnable': 'Aktifkan',
    'adhanNoPermission':
        'Izin notifikasi belum diberikan. Aktifkan dulu di Pengaturan Android > Aplikasi > Taqwa > Notifikasi.',
    'adhanBattery':
        'Jika notifikasi telat, bebaskan Taqwa dari penghemat baterai di Pengaturan Android > Aplikasi > Taqwa > Baterai.',
    // Material You & OLED
    'dynamicColor': 'Dinamis',
    'dynamicDesc': 'Ikuti warna sistem (Material You, Android 12+)',
    'oledBlack': 'Hitam Pekat (OLED)',
    'oledDesc': 'Latar hitam total di mode gelap, hemat baterai',
    // Ramadhan
    'ramadhanKareem': 'Ramadhan Kareem',
    'iftarIn': 'Menuju berbuka',
    'maghribPassed': 'Selamat berbuka',
    // Doa harian
    'duaTab': 'Doa',
    'duaSubtitle':
        'Doa-doa pilihan dari Al-Qur\'an dan as-Sunnah yang sahih beserta riwayatnya',
    // Ayat hari ini
    'dailyVerse': 'Ayat Hari Ini',
    'share': 'Bagikan',
    'rateLowThanks':
        'Terima kasih atas masukannya, kami akan terus memperbaiki Taqwa.',
    // Onboarding
    'obSkip': 'Lewati',
    'obNext': 'Lanjut',
    'obStart': 'Mulai',
    'obWelcomeTitle': 'Ahlan wa Sahlan',
    'obWelcomeDesc':
        'Taqwa menemanimu dengan jadwal shalat resmi Kemenag, Al-Qur\'an, kiblat akurat, dzikir harian, dan kalender Hijriyah.',
    'obLangTitle': 'Pilih Bahasa',
    'obLangDesc': 'Kamu bisa mengubahnya kapan saja di Pengaturan.',
    'obCityTitle': 'Pilih Kotamu',
    'obCityDesc':
        'Jadwal shalat mengikuti kota pilihanmu — data resmi Kemenag RI.',
    'obUseLocation': 'Gunakan Lokasi Saya',
    'obSearchCity': 'Cari kota...',
    'obLocating': 'Mencari lokasi...',
    'obLocationFailed': 'Lokasi tidak ditemukan, silakan pilih kota manual.',
    'obFeatTitle': 'Lengkap dalam Satu Aplikasi',
    'obFeat1t': 'Jadwal Shalat Akurat',
    'obFeat1d': 'Data resmi Kemenag RI + Imsak & Dhuha',
    'obFeat2t': 'Al-Qur\'an & Terjemah',
    'obFeat2d': 'Arab, latin, terjemah + pembatas buku',
    'obFeat3t': 'Kiblat Presisi',
    'obFeat3d': 'Kompas mulus dengan sensor fusion',
    'obFeat4t': 'Dzikir & Kalender',
    'obFeat4d': 'Dzikir pagi-petang + kalender Hijriyah',
  },
  'en': {
    'appTagline': 'A light for every moment of worship',
    'retry': 'Retry',
    // Navigation
    'navPrayer': 'Prayer',
    'navQibla': 'Qibla',
    'navQuran': 'Qur\'an',
    'navDhikr': 'Dhikr',
    'navSettings': 'Settings',
    // Screen headers
    'titlePrayer': 'Prayer Times',
    'prayerSubtitle': 'Official Kemenag RI schedule',
    'titleQibla': 'Qibla Direction',
    'qiblaSubtitle':
        'Point your phone until the Ka\'bah marker sits under the needle',
    'titleQuran': 'Al-Qur\'an',
    'quranSubtitle': '114 Surahs • Arabic, Latin & Indonesian translation',
    'titleDhikr': 'Morning & Evening Dhikr',
    'dhikrSubtitle': 'Daily litanies from the Sunnah of the Prophet ﷺ',
    'titleSettings': 'Settings',
    'settingsSubtitle': 'Make Taqwa look the way you like',
    // Prayer screen
    'selectCity': 'Select City',
    'cityZoneNote': 'Time zone follows the selected city',
    'scheduleToday': 'Today\'s Schedule',
    'calendarEntryTitle': 'Hijri & Gregorian Calendar',
    'calendarEntrySubtitle': 'Ayyamul Bidh fasting, Islamic events & notes',
    'imsakNote': 'Suhoor ends',
    'sunriseNote': 'Sunrise',
    'dhuhaNote': 'Dhuha time begins',
    'notPrayerTime': 'Not a prayer time',
    'loadFailed': 'Failed to load schedule',
    'checkConnection': 'Check your internet connection and try again.',
    'noSurahFound': 'No surah found.',
    // Surah detail
    'readMode': 'Reading Mode',
    'fullMode': 'Full',
    'tafsir': 'Tafsir',
    'tafsirSource':
        'Tafsir Wajiz Kemenag RI — based on classical tafsir (ath-Thabari, Ibn Kathir, al-Baghawi).',
    'tafsirLoading': 'Loading tafsir...',
    'tafsirFailed': 'Failed to load tafsir. Try again.',
    'finishedSurah': 'Finished reading',
    'nextSurah': 'Next Surah',
    'prevSurah': 'Previous',
    'ayahLoadFailed': 'Failed to load verses',
    'bookmarkRemoved': 'Bookmark removed.',
    'bookmarkSavedPrefix': 'Bookmark:',
    // The Prophet's Prayer
    'sifatEntryTitle': 'The Prophet\'s Prayer ﷺ',
    'sifatEntrySubtitle': 'Movements & recitations per the Sunnah',
    'sifatTitle': 'The Prophet\'s Prayer ﷺ',
    'sifatSubtitle':
        '"Pray as you have seen me praying" (Sahih al-Bukhari)',
    'sifatRecitation': 'Recitation',
    'sifatSource':
        'Summarized from Sifat Salat an-Nabi by Shaykh al-Albani and the guidance of Sunni scholars.',
    // Qur'an
    'searchSurah': 'Search surah...',
    'bookmarkSection': 'BOOKMARK',
    'continueLabel': 'Continue',
    // Dhikr
    'tabMorning': 'Morning',
    'tabEvening': 'Evening',
    // Settings
    'secAppearance': 'APPEARANCE',
    'modeLight': 'Light',
    'modeDark': 'Dark',
    'modeSystem': 'System',
    'secPalette': 'THEME COLOR',
    'secLanguage': 'LANGUAGE',
    'secBookmark': 'BOOKMARK',
    'bookmarkEmpty': 'No bookmark yet',
    'bookmarkEmptyDesc': 'Mark a verse while reading the Qur\'an',
    'bookmarkSaved': 'Saved automatically on device',
    'verse': 'Verse',
    'delete': 'Delete',
    'secAbout': 'ABOUT',
    'aboutDesc':
        'Prayer Times, Qur\'an, Qibla, Dhikr & Hijri Calendar for Indonesia.\n'
        'Prayer schedule: official Kemenag RI data (myQuran API).\n'
        'Qur\'an: EQuran.id & AlQuran Cloud.',
    'rateTitle': 'Rate Taqwa',
    'rateSubtitle': 'Enjoying Taqwa? Support us with 5 stars on the Play Store',
    'rateDialogTitle': 'Enjoying Taqwa?',
    'rateDialogDesc': 'Your rating means a lot to us.',
    'rateSubmit': 'Submit',
    'rateLater': 'Later',
    'rateThanks': 'Thank you so much for your support!',
    // Modes & cache
    'mushafMode': 'Mushaf',
    'offlineData': 'Offline data (saved on device)',
    // Adhan notifications
    'secAdhan': 'NOTIFICATIONS & ADHAN',
    'adhanEnable': 'Prayer Time Reminders',
    'adhanEnableDesc': 'Adhan plays at each prayer time',
    'adhanSound': 'Adhan Sound',
    'adhanFull': 'Full Adhan',
    'adhanFullDesc': 'The complete call to prayer',
    'adhanTakbir': 'Takbir Only',
    'adhanTakbirDesc': 'Allahu Akbar 2x from the opening',
    'adhanNote':
        'A full month of reminders is scheduled and refreshed automatically. Adhan uses the alarm volume stream. Audio: CC0 recording from Wikimedia Commons.',
    'adhanTest': 'Test Sound',
    'exactAlarmOn': 'Precise alarms on — adhan plays right on time',
    'exactAlarmOff':
        'Precise alarms off — reminders may be late. Tap to enable.',
    'exactAlarmEnable': 'Enable',
    'adhanNoPermission':
        'Notification permission not granted. Enable it in Android Settings > Apps > Taqwa > Notifications.',
    'adhanBattery':
        'If reminders arrive late, exempt Taqwa from battery optimization in Android Settings > Apps > Taqwa > Battery.',
    // Material You & OLED
    'dynamicColor': 'Dynamic',
    'dynamicDesc': 'Follow system colors (Material You, Android 12+)',
    'oledBlack': 'Pure Black (OLED)',
    'oledDesc': 'True black background in dark mode, saves battery',
    // Ramadhan
    'ramadhanKareem': 'Ramadhan Kareem',
    'iftarIn': 'Until iftar',
    'maghribPassed': 'Happy iftar',
    // Daily duas
    'duaTab': 'Duas',
    'duaSubtitle':
        'Selected duas from the Qur\'an and authentic Sunnah with their sources',
    // Verse of the day
    'dailyVerse': 'Verse of the Day',
    'share': 'Share',
    'rateLowThanks':
        'Thanks for the feedback, we will keep improving Taqwa.',
    // Onboarding
    'obSkip': 'Skip',
    'obNext': 'Next',
    'obStart': 'Get Started',
    'obWelcomeTitle': 'Ahlan wa Sahlan',
    'obWelcomeDesc':
        'Taqwa accompanies you with official Kemenag prayer times, the Qur\'an, an accurate qibla compass, daily dhikr, and a Hijri calendar.',
    'obLangTitle': 'Choose Language',
    'obLangDesc': 'You can change this anytime in Settings.',
    'obCityTitle': 'Choose Your City',
    'obCityDesc':
        'Prayer times follow your city — official Kemenag RI data.',
    'obUseLocation': 'Use My Location',
    'obSearchCity': 'Search city...',
    'obLocating': 'Locating...',
    'obLocationFailed': 'Location unavailable, please pick a city manually.',
    'obFeatTitle': 'All in One App',
    'obFeat1t': 'Accurate Prayer Times',
    'obFeat1d': 'Official Kemenag RI data + Imsak & Dhuha',
    'obFeat2t': 'Qur\'an & Translation',
    'obFeat2d': 'Arabic, latin, translation + bookmark',
    'obFeat3t': 'Precise Qibla',
    'obFeat3d': 'Smooth compass with sensor fusion',
    'obFeat4t': 'Dhikr & Calendar',
    'obFeat4d': 'Morning-evening dhikr + Hijri calendar',
  },
};

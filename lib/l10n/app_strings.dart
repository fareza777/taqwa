import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sistem bahasa ringan untuk Taqwa (Indonesia / English).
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

final l10n = L10n();

const Map<String, Map<String, String>> _strings = {
  'id': {
    'appTagline': 'Cahaya sunnah untuk setiap waktu ibadahmu',
    'retry': 'Coba Lagi',
    // Navigasi
    'navPrayer': 'Shalat',
    'navQibla': 'Kiblat',
    'navQuran': 'Qur\'an',
    'navDhikr': 'Dzikir',
    'navSettings': 'Atur',
    // Header halaman
    'titlePrayer': 'Waktu Shalat',
    'prayerSubtitle': 'Jadwal resmi Kemenag RI & astronomi offline',
    'titleQibla': 'Arah Kiblat',
    'qiblaSubtitle':
        'Arahkan ponsel hingga penanda Ka\'bah tepat di bawah jarum',
    'titleQuran': 'Al-Qur\'an',
    'quranSubtitle': '114 Surat • 30 Juz • Tafsir & Murottal',
    'titleDhikr': 'Dzikir & Doa Sunnah',
    'dhikrSubtitle': 'Amalan harian sahih sesuai pemahaman Salafush Shalih',
    'titleSettings': 'Pengaturan',
    'settingsSubtitle': 'Sesuaikan jadwal, notifikasi & tampilan Taqwa',
    // Halaman shalat
    'selectCity': 'Pilih Lokasi / Kota',
    'useGpsAnywhere': 'Gunakan Lokasi GPS Saya (Di Mana Saja)',
    'gpsLocationLabel': 'Lokasi GPS Saya',
    'cityZoneNote': 'WIB/WITA/WIT sesuai zona lokasi',
    'scheduleToday': 'Jadwal Hari Ini',
    'nextPrayerLabel': 'Shalat Berikutnya',
    'countdownToPrayer': 'Menuju waktu shalat',
    'calendarEntryTitle': 'Kalender Hijriyah & Masehi',
    'calendarEntrySubtitle':
        'Puasa sunnah, Idul Fitri & Idul Adha sesuai sunnah',
    'calendarShortTitle': 'Kalender Hijriyah',
    'calendarShortDesc': 'Puasa sunnah & hari raya syar\'i',
    'imsakNote': 'Pengingat ±10 mnt sebelum Subuh; sahur boleh hingga adzan Subuh',
    'sunriseNote': 'Matahari terbit (akhir waktu Subuh)',
    'dhuhaNote': 'Awal waktu shalat sunnah Dhuha',
    'notPrayerTime': 'Bukan waktu shalat',
    'lastThirdNightTitle': 'Sepertiga Malam Terakhir',
    'lastThirdNightDesc': 'Waktu utama Qiyamullail, doa & sahur',
    'forbiddenTimesHeader': '3 Waktu Terlarang Shalat Sunnah Mutlak',
    'forbiddenNowTitle': 'Waktu Terlarang Shalat Sunnah',
    'fridayTitle': 'Hari Jumat — Penghulu Segala Hari',
    'fridaySunnahNote':
        'Disunnahkan mandi Jumat, membaca Surat Al-Kahfi, memperbanyak shalawat, dan berangkat awal ke masjid.',
    'loadFailed': 'Gagal memuat jadwal',
    'checkConnection': 'Periksa koneksi internet Anda lalu coba lagi.',
    'noSurahFound': 'Surat atau ayat tidak ditemukan.',
    // Kalender
    'hijriAdjustTitle': 'Koreksi Rukyatul Hilal',
    'hijriStandard': 'Standar Ummul Qura',
    'daysUnit': 'hari',
    'todayLabel': 'Hari Ini',
    // Kiblat
    'qiblaInterference':
        'Gangguan magnetik terdeteksi — jauhkan dari logam & gerakkan HP membentuk angka 8.',
    'qiblaGpsActive': 'Koordinat GPS aktif',
    'qiblaCityFallback': 'Menggunakan koordinat kota',
    'qiblaBearing': 'Sudut Kiblat',
    'qiblaDistance': 'Jarak Ka\'bah',
    'qiblaCoords': 'Koordinat',
    'qiblaLevelFlat': 'Posisi ponsel datar — pembacaan kompas optimal',
    'qiblaLevelTilt': 'Datarkan ponsel agar arah kompas lebih akurat',
    'qiblaTip':
        'Letakkan ponsel pada permukaan datar dan jauhkan dari casing magnet atau benda logam. Jika jarum tidak stabil, kalibrasi kompas dengan menggerakkan ponsel membentuk angka 8.',
    // Al-Qur'an & Detail Surah
    'tabSurah': 'Surah',
    'tabJuz': '30 Juz',
    'tabBookmarks': 'Tanda',
    'dailyTilawah': 'Tilawah Hari Ini',
    'khatamLabel': 'Khatam',
    'surahOfflineReady': 'surah tersimpan offline',
    'searchSurah': 'Cari surah...',
    'searchSurahOrAyah': 'Cari nama surah atau kata dalam ayat...',
    'ayahSearchHits': 'HASIL PENCARIAN AYAT OFFLINE',
    'surahListLoading': 'Daftar surat belum termuat. Coba lagi sesaat.',
    'quranLoadFailed': 'Gagal memuat Al-Qur\'an',
    'selectQari': 'Pilih Qari Murottal (Tanpa Musik)',
    'readingDisplay': 'Tampilan Baca Al-Qur\'an',
    'arabicFontSize': 'Ukuran Huruf Arab',
    'translationFontSize': 'Ukuran Terjemahan',
    'mushafWarmPaper': 'Kertas Mushaf Hangat',
    'mushafWarmPaperDesc': 'Warna krem lembut khusus mode Mushaf (terang)',
    'audioFailed': 'Gagal memutar murottal. Periksa koneksi internet Anda.',
    'readMode': 'Mode Baca',
    'fullMode': 'Lengkap',
    'tafsir': 'Tafsir',
    'tafsirSource':
        'Tafsir Wajiz Kemenag RI — merujuk tafsir klasik (ath-Thabari, Ibnu Katsir, al-Baghawi).',
    'tafsirLoading': 'Memuat tafsir...',
    'tafsirFailed': 'Tafsir gagal dimuat. Ketuk untuk mencoba lagi.',
    'finishedSurah': 'Selesai membaca',
    'nextSurah': 'Surah Berikutnya',
    'prevSurah': 'Sebelumnya',
    'ayahLoadFailed': 'Gagal memuat ayat',
    'bookmarkRemoved': 'Pembatas buku dihapus.',
    'bookmarkSavedPrefix': 'Pembatas buku:',
    'bookmarkSection': 'PEMBATAS BUKU',
    'continueLabel': 'Lanjutkan',
    // Sifat Shalat Nabi
    'sifatEntryTitle': 'Sifat Shalat Nabi ﷺ',
    'sifatEntrySubtitle': 'Gerakan & bacaan sahih',
    'sifatTitle': 'Sifat Shalat Nabi ﷺ',
    'sifatSubtitle':
        '"Shalluu kama ra\'aytumuuni ushalli" (HR. al-Bukhari no. 631)',
    'sifatRecitation': 'Bacaan',
    'sifatSource':
        'Disarikan dari kitab Sifat Shalat Nabi ﷺ karya Syaikh Muhammad Nashiruddin al-Albani rahimahullah dan panduan ulama Ahlussunnah wal Jama\'ah.',
    // Dzikir
    'tabMorning': 'Pagi',
    'tabEvening': 'Petang',
    'duaTab': 'Doa',
    'duaSubtitle':
        'Doa-doa harian sahih dari Al-Qur\'an dan as-Sunnah (Hisnul Muslim)',
    // Pengaturan
    'secAppearance': 'MODE TAMPILAN',
    'modeLight': 'Terang',
    'modeDark': 'Gelap',
    'modeSystem': 'Sistem',
    'secPalette': 'WARNA TEMA',
    'secLanguage': 'BAHASA',
    'secPrayerCalc': 'PERHITUNGAN SHALAT & HIJRIYAH',
    'calcMethodTitle': 'Metode Hitung Waktu Shalat',
    'hijriOffsetTitle': 'Koreksi Tanggal Hijriyah',
    'hijriOffsetDesc': 'Selaraskan dengan hasil rukyatul hilal / sidang itsbat',
    'secTilawah': 'AL-QUR\'AN & TILAWAH',
    'dailyTargetTitle': 'Target Tilawah Harian',
    'dailyTargetDesc': 'Pelacak istiqamah pribadi (tersimpan lokal)',
    'secBookmark': 'PEMBATAS BUKU',
    'bookmarkEmpty': 'Belum ada pembatas buku',
    'bookmarkEmptyDesc': 'Tandai ayat saat membaca Al-Qur\'an',
    'bookmarkSaved': 'Tersimpan di SQLite lokal perangkat',
    'verse': 'Ayat',
    'delete': 'Hapus',
    'secAbout': 'TENTANG',
    'aboutDesc':
        'Taqwa — Aplikasi Waktu Shalat, Al-Qur\'an, Kiblat, Dzikir & Kalender Hijriyah sesuai Al-Qur\'an dan as-Sunnah dengan pemahaman Salafush Shalih.\n'
        'Dikembangkan oleh F7 Developer. Tanpa musik, tanpa ilustrasi wajah makhluk bernyawa, dan 100% offline-first untuk jadwal shalat.',
    'rateTitle': 'Beri Nilai Taqwa',
    'rateSubtitle':
        'Suka dengan Taqwa? Dukung kami dengan bintang 5 di Play Store',
    'shareAppTitle': 'Bagikan Taqwa',
    'shareAppDesc': 'Ajak keluarga & sahabat menggunakan aplikasi sunnah ini',
    'rateDialogTitle': 'Suka dengan Taqwa?',
    'rateDialogDesc': 'Penilaianmu sangat berarti bagi kami.',
    'rateSubmit': 'Kirim',
    'rateLater': 'Nanti',
    'rateThanks': 'Jazakumullahu khairan atas dukungannya!',
    // Mode & cache
    'mushafMode': 'Mushaf',
    'offlineData': 'Data offline (tersimpan di perangkat)',
    // Notifikasi adzan & sunnah
    'secAdhan': 'NOTIFIKASI ADZAN & SUNNAH',
    'adhanEnable': 'Pengingat Waktu Shalat',
    'adhanEnableDesc': 'Rolling 14 hari otomatis lintas batas bulan (offline)',
    'adhanSound': 'Suara Adzan Default',
    'adhanFull': 'Adzan Penuh',
    'adhanFullDesc': 'Panggilan adzan lengkap',
    'adhanTakbir': 'Takbir Saja',
    'adhanTakbirDesc': 'Allahu Akbar 2x pembuka adzan',
    'prePrayerTitle': 'Pengingat Sebelum Waktu Shalat',
    'perPrayerAlerts': 'Atur Notifikasi Per Waktu Shalat',
    'sunnahRemindersTitle': 'Pengingat Amalan Sunnah',
    'dhikrRemindersTitle': 'Dzikir Pagi & Petang',
    'dhikrRemindersDesc': '20 menit setelah Subuh & Ashar',
    'fridayReminderTitle': 'Sunnah Hari Jumat',
    'fridayReminderDesc': 'Jumat 07:30 — Al-Kahfi, shalawat & mandi Jumat',
    'fastingReminderTitle': 'Puasa Sunnah (Malam Sebelumnya)',
    'fastingReminderDesc': '20:30 — Senin/Kamis, Ayyamul Bidh, Arafah & Asyura',
    'adhanNote':
        'Jadwal notifikasi diisi 14 hari ke depan lintas batas bulan secara offline dan diperbarui otomatis. Suara adzan memakai volume alarm.',
    'adhanTest': 'Coba Suara Adzan',
    'exactAlarmOn': 'Alarm presisi aktif — adzan berbunyi tepat waktu',
    'exactAlarmOff':
        'Alarm presisi nonaktif — notifikasi bisa telat. Ketuk untuk mengaktifkan.',
    'exactAlarmEnable': 'Aktifkan',
    'adhanNoPermission':
        'Izin notifikasi belum diberikan. Aktifkan dulu di Pengaturan Android > Aplikasi > Taqwa > Notifikasi.',
    'adhanBattery':
        'Jika notifikasi telat di HP Xiaomi/Oppo/Vivo/Samsung, bebaskan Taqwa dari penghemat baterai di Pengaturan Android > Aplikasi > Taqwa > Baterai.',
    // Material You & OLED
    'dynamicColor': 'Dinamis',
    'dynamicDesc': 'Ikuti warna sistem (Material You, Android 12+)',
    'oledBlack': 'Hitam Pekat (OLED)',
    'oledDesc': 'Latar hitam total di mode gelap, hemat baterai',
    // Ramadhan
    'ramadhanKareem': 'Bulan Ramadhan Mubarak',
    'ramadhanLastTen': '10 Malam Terakhir Ramadhan (Lailatul Qadar)',
    'iftarIn': 'Menuju berbuka (Maghrib)',
    'maghribPassed': 'Waktu berbuka telah tiba',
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
        'Taqwa menemanimu dengan jadwal shalat offline & Kemenag RI, Al-Qur\'an + Tafsir, kiblat akurat, dzikir sunnah sahih, dan kalender Hijriyah.',
    'obLangTitle': 'Pilih Bahasa',
    'obLangDesc': 'Kamu bisa mengubahnya kapan saja di Pengaturan.',
    'obCityTitle': 'Pilih Kotamu',
    'obCityDesc':
        'Jadwal shalat mengikuti kota pilihanmu — akurat & bisa offline.',
    'obUseLocation': 'Gunakan Lokasi Saya',
    'obSearchCity': 'Cari kota...',
    'obLocating': 'Mencari lokasi...',
    'obLocationFailed': 'Lokasi tidak ditemukan, silakan pilih kota manual.',
    'obFeatTitle': 'Lengkap Sesuai Sunnah',
    'obFeat1t': 'Jadwal Shalat Offline-First',
    'obFeat1d': 'Kemenag RI + astronomi lokal, Sepertiga Malam & Waktu Terlarang',
    'obFeat2t': 'Al-Qur\'an, Tafsir & Murottal',
    'obFeat2d': '30 Juz, SQLite offline, Tafsir Wajiz/Ibnu Katsir/As-Sa\'di & Qari',
    'obFeat3t': 'Kiblat Presisi & Level',
    'obFeat3d': 'Kompas sensor fusion + bubble level + deteksi magnetik',
    'obFeat4t': 'Dzikir Sahih & Kalender Syar\'i',
    'obFeat4d': 'Pagi-petang, Ba\'da Shalat, Tidur, Ruqyah & Puasa Sunnah',
  },
  'en': {
    'appTagline': 'Light of the Sunnah for every moment of worship',
    'retry': 'Retry',
    // Navigation
    'navPrayer': 'Prayer',
    'navQibla': 'Qibla',
    'navQuran': 'Qur\'an',
    'navDhikr': 'Dhikr',
    'navSettings': 'Settings',
    // Headers
    'titlePrayer': 'Prayer Times',
    'prayerSubtitle': 'Official Kemenag RI & offline astronomy',
    'titleQibla': 'Qibla Direction',
    'qiblaSubtitle':
        'Point your phone until the Ka\'bah marker sits under the needle',
    'titleQuran': 'Al-Qur\'an',
    'quranSubtitle': '114 Surahs • 30 Juz • Tafsir & Recitation',
    'titleDhikr': 'Sunnah Dhikr & Duas',
    'dhikrSubtitle': 'Authentic daily litanies upon the Manhaj of the Salaf',
    'titleSettings': 'Settings',
    'settingsSubtitle': 'Customize schedule, alerts & appearance',
    // Prayer screen
    'selectCity': 'Select Location / City',
    'useGpsAnywhere': 'Use My GPS Location (Worldwide)',
    'gpsLocationLabel': 'My GPS Location',
    'cityZoneNote': 'Time zone follows the selected location',
    'scheduleToday': 'Today\'s Schedule',
    'nextPrayerLabel': 'Next Prayer',
    'countdownToPrayer': 'Time remaining',
    'calendarEntryTitle': 'Hijri & Gregorian Calendar',
    'calendarEntrySubtitle': 'Sunnah fasting, Eid al-Fitr & Eid al-Adha',
    'calendarShortTitle': 'Hijri Calendar',
    'calendarShortDesc': 'Sunnah fasting & Islamic Eid',
    'imsakNote': 'Reminder ~10m before Fajr; suhoor continues until Fajr adhan',
    'sunriseNote': 'Sunrise (end of Fajr time)',
    'dhuhaNote': 'Dhuha voluntary prayer begins',
    'notPrayerTime': 'Not a prayer time',
    'lastThirdNightTitle': 'Last Third of the Night',
    'lastThirdNightDesc': 'Best time for Qiyamullail, dua & suhoor',
    'forbiddenTimesHeader': '3 Forbidden Voluntary Prayer Windows',
    'forbiddenNowTitle': 'Forbidden Prayer Window Active',
    'fridayTitle': 'Friday — Master of All Days',
    'fridaySunnahNote':
        'Recommended to perform ghusl, recite Surah Al-Kahf, send abundant salawat, and arrive early at the masjid.',
    'loadFailed': 'Failed to load schedule',
    'checkConnection': 'Check your internet connection and try again.',
    'noSurahFound': 'No matching surah or verse found.',
    // Calendar
    'hijriAdjustTitle': 'Hilal Sighting Adjustment',
    'hijriStandard': 'Umm al-Qura Standard',
    'daysUnit': 'day(s)',
    'todayLabel': 'Today',
    // Qibla
    'qiblaInterference':
        'Magnetic interference detected — move away from metal & calibrate in a figure-8 motion.',
    'qiblaGpsActive': 'Live GPS coordinates active',
    'qiblaCityFallback': 'Using selected city coordinates',
    'qiblaBearing': 'Qibla Bearing',
    'qiblaDistance': 'Distance',
    'qiblaCoords': 'Coordinates',
    'qiblaLevelFlat': 'Phone is flat — optimal compass accuracy',
    'qiblaLevelTilt': 'Hold phone flat for accurate Qibla direction',
    'qiblaTip':
        'Place your phone on a flat surface away from magnetic cases or metal objects. If the needle drifts, calibrate by moving the phone in a figure-8 pattern.',
    // Qur'an
    'tabSurah': 'Surah',
    'tabJuz': '30 Juz',
    'tabBookmarks': 'Saved',
    'dailyTilawah': 'Today\'s Reading',
    'khatamLabel': 'Khatam',
    'surahOfflineReady': 'surahs saved offline',
    'searchSurah': 'Search surah...',
    'searchSurahOrAyah': 'Search surah name or verse keywords...',
    'ayahSearchHits': 'OFFLINE VERSE SEARCH RESULTS',
    'surahListLoading': 'Surah list is still loading. Please try again.',
    'quranLoadFailed': 'Failed to load Al-Qur\'an',
    'selectQari': 'Select Reciter (No Music)',
    'readingDisplay': 'Qur\'an Reading Display',
    'arabicFontSize': 'Arabic Font Size',
    'translationFontSize': 'Translation Font Size',
    'mushafWarmPaper': 'Warm Mushaf Paper',
    'mushafWarmPaperDesc': 'Soft cream paper tint in light Mushaf mode',
    'audioFailed': 'Could not play recitation. Check your internet connection.',
    'readMode': 'Reading Mode',
    'fullMode': 'Full',
    'tafsir': 'Tafsir',
    'tafsirSource':
        'Tafsir Wajiz Kemenag RI — based on classical tafsir (ath-Thabari, Ibn Kathir, al-Baghawi).',
    'tafsirLoading': 'Loading tafsir...',
    'tafsirFailed': 'Failed to load tafsir. Tap to retry.',
    'finishedSurah': 'Finished reading',
    'nextSurah': 'Next Surah',
    'prevSurah': 'Previous',
    'ayahLoadFailed': 'Failed to load verses',
    'bookmarkRemoved': 'Bookmark removed.',
    'bookmarkSavedPrefix': 'Bookmark:',
    'bookmarkSection': 'BOOKMARK',
    'continueLabel': 'Continue',
    // Prophet's Prayer
    'sifatEntryTitle': 'Prophet\'s Prayer ﷺ',
    'sifatEntrySubtitle': 'Authentic postures & words',
    'sifatTitle': 'The Prophet\'s Prayer ﷺ',
    'sifatSubtitle':
        '"Pray as you have seen me praying" (Sahih al-Bukhari no. 631)',
    'sifatRecitation': 'Recitation',
    'sifatSource':
        'Summarized from Sifat Salat an-Nabi by Shaykh Muhammad Nasiruddin al-Albani and the guidance of Ahlussunnah scholars.',
    // Dhikr
    'tabMorning': 'Morning',
    'tabEvening': 'Evening',
    'duaTab': 'Duas',
    'duaSubtitle':
        'Authentic daily supplications from the Qur\'an & Sunnah (Hisnul Muslim)',
    // Settings
    'secAppearance': 'APPEARANCE',
    'modeLight': 'Light',
    'modeDark': 'Dark',
    'modeSystem': 'System',
    'secPalette': 'THEME COLOR',
    'secLanguage': 'LANGUAGE',
    'secPrayerCalc': 'PRAYER CALCULATION & HIJRI',
    'calcMethodTitle': 'Prayer Calculation Method',
    'hijriOffsetTitle': 'Hijri Date Correction',
    'hijriOffsetDesc': 'Align calendar with local moon sighting (rukyat)',
    'secTilawah': 'QUR\'AN & DAILY READING',
    'dailyTargetTitle': 'Daily Reading Target',
    'dailyTargetDesc': 'Private consistency tracker (stored locally)',
    'secBookmark': 'BOOKMARKS',
    'bookmarkEmpty': 'No bookmark yet',
    'bookmarkEmptyDesc': 'Mark verses while reading the Qur\'an',
    'bookmarkSaved': 'Saved in local SQLite database',
    'verse': 'Verse',
    'delete': 'Clear All',
    'secAbout': 'ABOUT',
    'aboutDesc':
        'Taqwa — Prayer Times, Al-Qur\'an, Qibla, Authentic Dhikr & Hijri Calendar based on the Qur\'an and Sunnah upon the understanding of the Salaf.\n'
        'Built by F7 Developer. No music, no facial depictions of living beings, and 100% offline-first prayer engine.',
    'rateTitle': 'Rate Taqwa',
    'rateSubtitle': 'Enjoying Taqwa? Support us with 5 stars on Google Play',
    'shareAppTitle': 'Share Taqwa',
    'shareAppDesc': 'Invite family & friends to use this Sunnah app',
    'rateDialogTitle': 'Enjoying Taqwa?',
    'rateDialogDesc': 'Your rating means a lot to us.',
    'rateSubmit': 'Submit',
    'rateLater': 'Later',
    'rateThanks': 'Jazakumullahu khairan for your support!',
    // Mode & cache
    'mushafMode': 'Mushaf',
    'offlineData': 'Offline data (saved on device)',
    // Adhan & sunnah
    'secAdhan': 'ADHAN & SUNNAH REMINDERS',
    'adhanEnable': 'Prayer Time Reminders',
    'adhanEnableDesc': 'Automatic 14-day rolling offline schedule',
    'adhanSound': 'Default Adhan Sound',
    'adhanFull': 'Full Adhan',
    'adhanFullDesc': 'The complete call to prayer',
    'adhanTakbir': 'Takbir Only',
    'adhanTakbirDesc': 'Allahu Akbar 2x opening',
    'prePrayerTitle': 'Pre-Prayer Reminder',
    'perPrayerAlerts': 'Per-Prayer Alert Mode',
    'sunnahRemindersTitle': 'Sunnah Reminders',
    'dhikrRemindersTitle': 'Morning & Evening Dhikr',
    'dhikrRemindersDesc': '20 minutes after Fajr & Asr',
    'fridayReminderTitle': 'Friday Sunnah Reminder',
    'fridayReminderDesc': 'Friday 07:30 — Al-Kahf, salawat & ghusl',
    'fastingReminderTitle': 'Sunnah Fasting (Night Before)',
    'fastingReminderDesc': '20:30 — Mon/Thu, Ayyamul Bidh, Arafah & Ashura',
    'adhanNote':
        '14 days of cross-month reminders are scheduled offline and topped up automatically. Adhan uses the alarm audio stream.',
    'adhanTest': 'Test Adhan Sound',
    'exactAlarmOn': 'Precise alarms on — adhan plays right on time',
    'exactAlarmOff':
        'Precise alarms off — reminders may be late. Tap to enable.',
    'exactAlarmEnable': 'Enable',
    'adhanNoPermission':
        'Notification permission not granted. Enable it in Android Settings > Apps > Taqwa > Notifications.',
    'adhanBattery':
        'If reminders arrive late on Xiaomi/Oppo/Vivo/Samsung, exempt Taqwa from battery optimization in Android Settings > Apps > Taqwa > Battery.',
    // Material You & OLED
    'dynamicColor': 'Dynamic',
    'dynamicDesc': 'Follow system colors (Material You, Android 12+)',
    'oledBlack': 'Pure Black (OLED)',
    'oledDesc': 'True black background in dark mode, saves battery',
    // Ramadhan
    'ramadhanKareem': 'Blessed Month of Ramadhan',
    'ramadhanLastTen': 'Last 10 Nights of Ramadhan (Laylatul Qadr)',
    'iftarIn': 'Until iftar (Maghrib)',
    'maghribPassed': 'Time for iftar has arrived',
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
        'Taqwa accompanies you with offline & Kemenag RI prayer times, Qur\'an + Tafsir, accurate Qibla, authentic Sunnah dhikr, and a Hijri calendar.',
    'obLangTitle': 'Choose Language',
    'obLangDesc': 'You can change this anytime in Settings.',
    'obCityTitle': 'Choose Your City',
    'obCityDesc': 'Prayer times follow your city — accurate & works offline.',
    'obUseLocation': 'Use My Location',
    'obSearchCity': 'Search city...',
    'obLocating': 'Locating...',
    'obLocationFailed': 'Location unavailable, please pick a city manually.',
    'obFeatTitle': 'Complete Upon the Sunnah',
    'obFeat1t': 'Offline-First Prayer Times',
    'obFeat1d': 'Kemenag RI + local astronomy, Last Third & Forbidden times',
    'obFeat2t': 'Qur\'an, Tafsir & Murottal',
    'obFeat2d': '30 Juz, SQLite offline, Wajiz/Ibn Kathir/As-Sa\'di & Qaris',
    'obFeat3t': 'Precision Qibla & Level',
    'obFeat3d': 'Sensor fusion compass + bubble level + interference alert',
    'obFeat4t': 'Authentic Dhikr & Calendar',
    'obFeat4d': 'Morning/Evening, Post-Prayer, Sleep, Ruqyah & Sunnah Fasting',
  },
};

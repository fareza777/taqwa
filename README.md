# Taqwa v2.0

Aplikasi **Waktu Shalat, Al-Qur'an, Kiblat, Dzikir & Kalender Hijriyah** berdasarkan Al-Qur'an dan as-Sunnah sesuai pemahaman Salafush Shalih — dikembangkan oleh **F7 Developer**.

## Fitur Utama (v2.0.0)
- **Jadwal Shalat Offline-First:** Engine astronomi lokal (Kemenag RI, Ummul Qura, MWL, MUIS, Mesir) mendukung koordinat GPS di mana saja di dunia, sinkronisasi resmi Kemenag RI (myQuran), **Sepertiga Malam Terakhir**, dan penanda **3 Waktu Terlarang Shalat Sunnah**.
- **Notifikasi Adzan & Sunnah:** Rolling 14 hari lintas batas bulan (offline), pengaturan granular per shalat (Adzan / Takbir / Senyap / Mati), pengingat sebelum waktu shalat (5/10/15 menit), serta pengingat Dzikir Pagi & Petang, Sunnah Hari Jumat, dan Puasa Sunnah.
- **Al-Qur'an, Tafsir & Murottal:** Penyimpanan lokal **SQLite** dengan pencarian ayat offline, daftar **30 Juz**, **Multi-Bookmark**, penanda **15 Ayat Sajdah**, pilihan **Tafsir** (Wajiz Kemenag ID, Mukhtashar Ibnu Katsir EN, Tafsir as-Sa'di AR), kontrol ukuran huruf & kertas Mushaf hangat, pelacak tilawah harian/khatam pribadi, serta pemutar **Murottal Qari Ahlussunnah** per ayat dengan mode ulang hafalan (1×/3×/∞) — murni tilawah tanpa musik.
- **Dzikir & Doa Sahih:** 5 kategori terkurasi (*Hisnul Muslim* & tahqiq Syaikh al-Albani): Dzikir Pagi, Dzikir Petang, Dzikir Setelah Shalat Fardhu, Dzikir Sebelum Tidur, dan Ruqyah Syar'iyyah + Doa Harian sahih dengan penyimpanan progres harian otomatis.
- **Sifat Shalat Nabi ﷺ:** Panduan gerakan (ilustrasi siluet polos tanpa detail wajah) & bacaan lengkap dengan status fiqih (Rukun/Wajib/Sunnah), dalil hadits, duduk iftirasy vs tawarruk, serta doa perlindungan 4 perkara sebelum salam.
- **Kalender Hijriyah Syar'i:** Hanya memuat puasa wajib/sunnah sahih, Idul Fitri, Idul Adha, dan Hari Tasyrik, lengkap dengan koreksi rukyatul hilal (`-2` s.d. `+2` hari).
- **Kompas Kiblat Presisi:** Sensor fusion + koreksi deklinasi magnetik, deteksi gangguan magnetik, dan indikator datar (*bubble level*).

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../data/indonesia_cities.dart';
import 'prayer_service.dart';

/// Mengatur pengingat waktu shalat dengan suara adzan.
///
/// Catatan penting Android:
/// - Channel bersifat immutable setelah dibuat. Karena itu ID channel
///   diberi versi (`_v2`); bila atribut berubah, naikkan versinya.
/// - Suara memakai audio stream ALARM (bukan notifikasi) agar adzan tetap
///   terdengar walau volume notifikasi kecil — persis seperti aplikasi alarm.
class NotificationService extends ChangeNotifier {
  static const _enabledKey = 'siraj_adhan_enabled';
  static const _soundKey = 'siraj_adhan_sound'; // 'full' | 'takbir'
  static const _cityKey = 'siraj_selected_city';
  static const _channelVersion = 'v2';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool enabled = false;

  /// 'full' = adzan penuh, 'takbir' = Allahu Akbar 2x pembuka adzan.
  String sound = 'full';

  String get _channelId => 'adhan_${sound}_$_channelVersion';
  String get _channelName =>
      sound == 'full' ? 'Adzan Penuh' : 'Adzan Takbir';

  Future<void> init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(await _resolveTimezoneName()));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: androidInit),
    );

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    // Bersihkan channel versi lama (immutable, tidak bisa diubah atributnya).
    await android?.deleteNotificationChannel('adhan_full');
    await android?.deleteNotificationChannel('adhan_takbir');
    await android?.createNotificationChannel(_channel('full'));
    await android?.createNotificationChannel(_channel('takbir'));

    final prefs = await SharedPreferences.getInstance();
    enabled = prefs.getBool(_enabledKey) ?? false;
    sound = prefs.getString(_soundKey) ?? 'full';
    _initialized = true;
    notifyListeners();
  }

  /// Nama zona waktu perangkat, dengan fallback berdasarkan offset UTC
  /// (WIB / WITA / WIT) bila deteksi gagal — penting agar jadwal tidak
  /// meleset 1-2 jam di luar Jawa.
  Future<String> _resolveTimezoneName() async {
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.getLocation(name); // validasi ada di database zona
      return name;
    } catch (_) {
      final offsetHours = DateTime.now().timeZoneOffset.inHours;
      return switch (offsetHours) {
        9 => 'Asia/Jayapura',
        8 => 'Asia/Makassar',
        _ => 'Asia/Jakarta',
      };
    }
  }

  AndroidNotificationChannel _channel(String s) => AndroidNotificationChannel(
        'adhan_${s}_$_channelVersion',
        s == 'full' ? 'Adzan Penuh' : 'Adzan Takbir',
        description: 'Pengingat waktu shalat dengan suara adzan',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('adhan_$s'),
        // Kunci agar adzan terdengar: pakai volume ALARM, bukan notifikasi.
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );

  Future<IndonesiaCity> _currentCity() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_cityKey);
    if (name != null) {
      final match = indonesiaCities.where((c) => c.name == name);
      if (match.isNotEmpty) return match.first;
    }
    return defaultCity;
  }

  Future<bool> _canScheduleExact() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.canScheduleExactNotifications() ?? true;
  }

  /// Status alarm presisi — untuk indikator di halaman pengaturan.
  Future<bool> canScheduleExact() => _canScheduleExact();

  /// Membuka halaman sistem "Alarm & pengingat" agar pengguna bisa
  /// mengaktifkan izin bila belum diberikan.
  Future<void> openExactAlarmSettings() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestExactAlarmsPermission();
  }

  Future<void> setEnabled(bool value) async {
    if (value) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      final granted = await android?.areNotificationsEnabled() ?? true;
      if (!granted) {
        // Izin ditolak: saklar kembali mati agar tidak menipu pengguna.
        enabled = false;
        notifyListeners();
        return;
      }
      if (!await _canScheduleExact()) {
        await android?.requestExactAlarmsPermission();
      }
    }
    enabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, value);
    if (value) {
      await reschedule();
    } else {
      await _plugin.cancelAll();
    }
  }

  Future<void> setSound(String value) async {
    sound = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_soundKey, value);
    if (enabled) await reschedule();
  }

  /// Menjadwalkan ulang seluruh notifikasi bulan berjalan.
  /// Dipanggil saat aplikasi dibuka, kota diganti, atau pengaturan berubah.
  Future<void> reschedule() async {
    if (!enabled || !_initialized) return;
    await _plugin.cancelAll();
    final exact = await _canScheduleExact();
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    try {
      final city = await _currentCity();
      final now = DateTime.now();
      final days = await PrayerService()
          .getMonthSchedule(city, now.year, now.month);
      var id = 0;
      for (final day in days) {
        for (final e in day.entries.where((e) => e.isPrayer)) {
          if (e.time.isBefore(now)) continue;
          // Try/catch per jadwal: satu gagal tidak membatalkan semua.
          try {
            await _plugin.zonedSchedule(
              id++,
              'Waktu Shalat ${e.name}',
              'Sudah masuk waktu ${e.name} pukul ${e.formattedTime()} • ${city.name}',
              tz.TZDateTime.from(e.time, tz.local),
              _details(),
              androidScheduleMode: mode,
            );
          } catch (_) {
            continue;
          }
        }
      }
    } catch (_) {
      // Offline & belum ada cache bulanan — dicoba lagi saat aplikasi dibuka.
    }
  }

  /// Notifikasi uji coba langsung — untuk memastikan suara adzan terdengar.
  /// Mengembalikan false bila izin notifikasi belum diberikan.
  Future<bool> showTestAdhan() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    final granted = await android?.areNotificationsEnabled() ?? true;
    if (!granted) return false;
    await _plugin.show(
      9999,
      'Waktu Shalat Dzuhur',
      'Uji coba suara adzan • pukul 12:02',
      _details(),
    );
    return true;
  }

  NotificationDetails _details() => NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Pengingat waktu shalat dengan suara adzan',
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
          playSound: true,
          // Untuk Android < 8 (channel diabaikan), suara diambil dari sini.
          sound: RawResourceAndroidNotificationSound('adhan_$sound'),
          audioAttributesUsage: AudioAttributesUsage.alarm,
          visibility: NotificationVisibility.public,
          ticker: 'Waktu shalat telah tiba',
        ),
      );
}

/// Instance global.
final notificationService = NotificationService();

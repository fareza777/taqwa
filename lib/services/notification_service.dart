import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../data/islamic_events.dart';
import 'prayer_service.dart';
import 'prayer_settings_controller.dart';

/// Mode notifikasi per waktu shalat.
enum PrayerAlertMode {
  full('full'),
  takbir('takbir'),
  silent('silent'),
  off('off');

  const PrayerAlertMode(this.id);
  final String id;

  static PrayerAlertMode fromId(String? id, {PrayerAlertMode fallback = PrayerAlertMode.full}) {
    for (final m in values) {
      if (m.id == id) return m;
    }
    return fallback;
  }
}

/// Mengatur pengingat waktu shalat (rolling 14 hari lintas batas bulan, 100%
/// offline-safe), mode per waktu shalat, pengingat sebelum adzan, serta
/// pengingat amalan sunnah (Dzikir Pagi-Petang, Jumat, Puasa Sunnah).
class NotificationService extends ChangeNotifier {
  static const _enabledKey = 'siraj_adhan_enabled';
  static const _soundKey = 'siraj_adhan_sound'; // 'full' | 'takbir'
  static const _preMinutesKey = 'taqwa_pre_prayer_minutes';
  static const _dhikrReminderKey = 'taqwa_dhikr_reminders';
  static const _fridayReminderKey = 'taqwa_friday_reminder';
  static const _fastingReminderKey = 'taqwa_fasting_reminder';
  static const _prayerModePrefix = 'taqwa_prayer_mode_';
  static const _channelVersion = 'v2';

  static const List<String> prayerKeys = [
    'Subuh',
    'Dzuhur',
    'Ashar',
    'Maghrib',
    'Isya',
  ];

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool enabled = false;

  /// Suara default: 'full' = adzan penuh, 'takbir' = takbir pembuka.
  String sound = 'full';

  /// Pengingat sebelum masuk waktu shalat (0 = nonaktif, 5, 10, 15 menit).
  int prePrayerMinutes = 0;

  /// Pengingat amalan sunnah opsional.
  bool dhikrReminders = false;
  bool fridayReminder = false;
  bool fastingReminder = false;

  /// Mode notifikasi per shalat (Subuh..Isya).
  final Map<String, PrayerAlertMode> prayerModes = {
    for (final p in prayerKeys) p: PrayerAlertMode.full,
  };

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
    await android?.deleteNotificationChannel('adhan_full');
    await android?.deleteNotificationChannel('adhan_takbir');
    await android?.createNotificationChannel(_adhanChannel('full'));
    await android?.createNotificationChannel(_adhanChannel('takbir'));
    await android?.createNotificationChannel(_silentChannel());
    await android?.createNotificationChannel(_sunnahChannel());

    final prefs = await SharedPreferences.getInstance();
    enabled = prefs.getBool(_enabledKey) ?? false;
    sound = prefs.getString(_soundKey) ?? 'full';
    prePrayerMinutes = prefs.getInt(_preMinutesKey) ?? 0;
    dhikrReminders = prefs.getBool(_dhikrReminderKey) ?? false;
    fridayReminder = prefs.getBool(_fridayReminderKey) ?? false;
    fastingReminder = prefs.getBool(_fastingReminderKey) ?? false;

    final defaultMode =
        sound == 'takbir' ? PrayerAlertMode.takbir : PrayerAlertMode.full;
    for (final p in prayerKeys) {
      final saved = prefs.getString('$_prayerModePrefix$p');
      prayerModes[p] = PrayerAlertMode.fromId(saved, fallback: defaultMode);
    }

    _initialized = true;
    notifyListeners();
  }

  Future<String> _resolveTimezoneName() async {
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.getLocation(name);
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

  AndroidNotificationChannel _adhanChannel(String s) =>
      AndroidNotificationChannel(
        'adhan_${s}_$_channelVersion',
        s == 'full' ? 'Adzan Penuh' : 'Adzan Takbir',
        description: 'Pengingat waktu shalat dengan suara adzan',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('adhan_$s'),
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );

  AndroidNotificationChannel _silentChannel() =>
      const AndroidNotificationChannel(
        'adhan_silent_$_channelVersion',
        'Pengingat Shalat Senyap',
        description: 'Notifikasi masuk waktu shalat tanpa suara adzan',
        importance: Importance.high,
        playSound: false,
      );

  AndroidNotificationChannel _sunnahChannel() =>
      const AndroidNotificationChannel(
        'taqwa_sunnah_v1',
        'Pengingat Amalan Sunnah',
        description: 'Pengingat persiapan shalat, dzikir pagi/petang, Jumat & puasa sunnah',
        importance: Importance.defaultImportance,
        playSound: true,
      );

  Future<bool> _canScheduleExact() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.canScheduleExactNotifications() ?? true;
  }

  Future<bool> canScheduleExact() => _canScheduleExact();

  Future<void> openExactAlarmSettings() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestExactAlarmsPermission();
  }

  Future<bool> _ensurePermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    final granted = await android?.areNotificationsEnabled() ?? true;
    if (!granted) return false;
    if (!await _canScheduleExact()) {
      await android?.requestExactAlarmsPermission();
    }
    return true;
  }

  Future<void> setEnabled(bool value) async {
    if (value) {
      final granted = await _ensurePermission();
      if (!granted) {
        enabled = false;
        notifyListeners();
        return;
      }
    }
    enabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, value);
    await reschedule();
  }

  /// Mengubah suara global (dan menerapkannya ke semua shalat yang sedang aktif).
  Future<void> setSound(String value) async {
    sound = value;
    final targetMode =
        value == 'takbir' ? PrayerAlertMode.takbir : PrayerAlertMode.full;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_soundKey, value);
    for (final p in prayerKeys) {
      if (prayerModes[p] == PrayerAlertMode.full ||
          prayerModes[p] == PrayerAlertMode.takbir) {
        prayerModes[p] = targetMode;
        await prefs.setString('$_prayerModePrefix$p', targetMode.id);
      }
    }
    notifyListeners();
    if (enabled) await reschedule();
  }

  Future<void> setPrayerMode(String prayerName, PrayerAlertMode mode) async {
    prayerModes[prayerName] = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prayerModePrefix$prayerName', mode.id);
    if (enabled) await reschedule();
  }

  Future<void> setPrePrayerMinutes(int minutes) async {
    prePrayerMinutes = minutes;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_preMinutesKey, minutes);
    if (enabled) await reschedule();
  }

  Future<void> setDhikrReminders(bool value) async {
    if (value && !await _ensurePermission()) return;
    dhikrReminders = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dhikrReminderKey, value);
    await reschedule();
  }

  Future<void> setFridayReminder(bool value) async {
    if (value && !await _ensurePermission()) return;
    fridayReminder = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_fridayReminderKey, value);
    await reschedule();
  }

  Future<void> setFastingReminder(bool value) async {
    if (value && !await _ensurePermission()) return;
    fastingReminder = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_fastingReminderKey, value);
    await reschedule();
  }

  /// Menjadwalkan ulang seluruh notifikasi untuk **14 hari ke depan**
  /// (lintas batas bulan, dihitung langsung 100% offline sehingga selalu andal).
  Future<void> reschedule() async {
    if (!_initialized) return;
    await _plugin.cancelAll();

    final anyActive =
        enabled || dhikrReminders || fridayReminder || fastingReminder;
    if (!anyActive) return;

    final exact = await _canScheduleExact();
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final location = prayerSettings.location;
    final now = DateTime.now();
    final days = PrayerService().getRollingSchedule(
      location: location,
      startDate: now,
      days: 14,
      method: prayerSettings.method,
    );

    var id = 100;
    for (final day in days) {
      // 1. Notifikasi shalat 5 waktu + pengingat sebelum waktu shalat.
      if (enabled) {
        for (final e in day.entries.where((e) => e.isPrayer)) {
          final pMode = prayerModes[e.name] ?? PrayerAlertMode.full;
          if (pMode == PrayerAlertMode.off) continue;

          if (e.time.isAfter(now)) {
            final isSubuh = e.name == 'Subuh';
            final body = isSubuh
                ? 'Ash-shalatu khairum minan naum • Waktu Subuh pukul ${e.formattedTime()} (${location.name})'
                : 'Sudah masuk waktu ${e.name} pukul ${e.formattedTime()} • ${location.name}';
            await _safeSchedule(
              id: id++,
              title: 'Waktu Shalat ${e.name}',
              body: body,
              when: e.time,
              details: _detailsForMode(pMode),
              mode: mode,
            );
          }

          if (prePrayerMinutes > 0) {
            final preTime = e.time.subtract(Duration(minutes: prePrayerMinutes));
            if (preTime.isAfter(now)) {
              await _safeSchedule(
                id: id++,
                title: '$prePrayerMinutes Menit Menuju ${e.name}',
                body:
                    'Bersiap wudhu & menuju masjid. ${e.name} pukul ${e.formattedTime()} (${location.name})',
                when: preTime,
                details: _sunnahDetails(),
                mode: mode,
              );
            }
          }
        }
      }

      // 2. Pengingat Dzikir Pagi & Petang.
      if (dhikrReminders) {
        final pagiTime = day.fajr.add(const Duration(minutes: 20));
        if (pagiTime.isAfter(now)) {
          await _safeSchedule(
            id: id++,
            title: 'Waktunya Dzikir Pagi',
            body: 'Mari amalkan dzikir pagi sesuai Sunnah agar dijaga Allah hingga petang.',
            when: pagiTime,
            details: _sunnahDetails(),
            mode: mode,
          );
        }
        final petangTime = day.asr.add(const Duration(minutes: 20));
        if (petangTime.isAfter(now)) {
          await _safeSchedule(
            id: id++,
            title: 'Waktunya Dzikir Petang',
            body: 'Mari amalkan dzikir petang sesuai Sunnah sebelum matahari terbenam.',
            when: petangTime,
            details: _sunnahDetails(),
            mode: mode,
          );
        }
      }

      // 3. Pengingat Sunnah Hari Jumat (pukul 07:30).
      if (fridayReminder && day.dateGregorian.weekday == DateTime.friday) {
        final friTime = DateTime(
          day.dateGregorian.year,
          day.dateGregorian.month,
          day.dateGregorian.day,
          7,
          30,
        );
        if (friTime.isAfter(now)) {
          await _safeSchedule(
            id: id++,
            title: 'Sunnah Hari Jumat',
            body: 'Jangan lupa membaca Surat Al-Kahfi, memperbanyak shalawat, mandi Jumat & berangkat awal ke masjid.',
            when: friTime,
            details: _sunnahDetails(),
            mode: mode,
          );
        }
      }

      // 4. Pengingat Puasa Sunnah malam sebelumnya (pukul 20:30).
      if (fastingReminder) {
        final tomorrow = day.dateGregorian.add(const Duration(days: 1));
        final tomorrowEvents = IslamicEvents.forDate(tomorrow)
            .where((e) => e.type == IslamicEventType.sunnah &&
                e.name.toLowerCase().contains('puasa'))
            .toList();
        if (tomorrowEvents.isNotEmpty) {
          final eveTime = DateTime(
            day.dateGregorian.year,
            day.dateGregorian.month,
            day.dateGregorian.day,
            20,
            30,
          );
          if (eveTime.isAfter(now)) {
            final names = tomorrowEvents.map((e) => e.name).join(' & ');
            await _safeSchedule(
              id: id++,
              title: 'Pengingat Puasa Sunnah Besok',
              body: 'Besok disunnahkan $names. Niatkan di malam hari & persiapkan sahur.',
              when: eveTime,
              details: _sunnahDetails(),
              mode: mode,
            );
          }
        }
      }
    }
  }

  Future<void> _safeSchedule({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required NotificationDetails details,
    required AndroidScheduleMode mode,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(when, tz.local),
        details,
        androidScheduleMode: mode,
      );
    } catch (_) {
      // Satu jadwal gagal tidak membatalkan jadwal lainnya.
    }
  }

  Future<bool> showTestAdhan() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    final granted = await android?.areNotificationsEnabled() ?? true;
    if (!granted) return false;
    final testMode =
        sound == 'takbir' ? PrayerAlertMode.takbir : PrayerAlertMode.full;
    await _plugin.show(
      9999,
      'Waktu Shalat Dzuhur',
      'Uji coba suara adzan • ${prayerSettings.location.name}',
      _detailsForMode(testMode),
    );
    return true;
  }

  NotificationDetails _detailsForMode(PrayerAlertMode mode) {
    if (mode == PrayerAlertMode.silent) {
      return const NotificationDetails(
        android: AndroidNotificationDetails(
          'adhan_silent_$_channelVersion',
          'Pengingat Shalat Senyap',
          channelDescription: 'Notifikasi masuk waktu shalat tanpa suara adzan',
          importance: Importance.high,
          priority: Priority.high,
          playSound: false,
          visibility: NotificationVisibility.public,
        ),
      );
    }
    final s = mode == PrayerAlertMode.takbir ? 'takbir' : 'full';
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'adhan_${s}_$_channelVersion',
        s == 'full' ? 'Adzan Penuh' : 'Adzan Takbir',
        channelDescription: 'Pengingat waktu shalat dengan suara adzan',
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('adhan_$s'),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        visibility: NotificationVisibility.public,
        ticker: 'Waktu shalat telah tiba',
      ),
    );
  }

  NotificationDetails _sunnahDetails() => const NotificationDetails(
        android: AndroidNotificationDetails(
          'taqwa_sunnah_v1',
          'Pengingat Amalan Sunnah',
          channelDescription:
              'Pengingat persiapan shalat, dzikir pagi/petang, Jumat & puasa sunnah',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          visibility: NotificationVisibility.public,
        ),
      );
}

final notificationService = NotificationService();

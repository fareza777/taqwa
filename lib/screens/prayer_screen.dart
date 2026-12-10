import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../app_theme.dart';
import '../data/daily_verses.dart';
import '../data/indonesia_cities.dart';
import '../data/islamic_events.dart';
import '../l10n/app_strings.dart';
import '../models/prayer_times.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_service.dart';
import '../services/prayer_settings_controller.dart';
import '../utils/hijri_util.dart';
import '../widgets/app_header.dart';
import '../widgets/islamic_pattern.dart';
import 'calendar_screen.dart';
import 'sifat_shalat_screen.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  final PrayerService _service = PrayerService();
  late PrayerSchedule _schedule;
  bool _syncing = false;
  Timer? _ticker;
  final ValueNotifier<DateTime> _nowNotifier = ValueNotifier(DateTime.now());
  int _lastDay = DateTime.now().day;

  @override
  void initState() {
    super.initState();
    // Instan 0 ms dari engine astronomi offline, lalu sinkron di latar belakang.
    _schedule = _service.getOfflineSchedule(
      location: prayerSettings.location,
      date: DateTime.now(),
    );
    prayerSettings.addListener(_onSettingsChanged);
    hijriController.addListener(_onSettingsChanged);
    _fetch();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      _nowNotifier.value = now;
      if (now.day != _lastDay) {
        _lastDay = now.day;
        _fetch();
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _nowNotifier.dispose();
    prayerSettings.removeListener(_onSettingsChanged);
    hijriController.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    if (!mounted) return;
    setState(() {
      _schedule = _service.getOfflineSchedule(
        location: prayerSettings.location,
        date: DateTime.now(),
      );
    });
    _fetch();
  }

  Future<void> _fetch() async {
    if (mounted) setState(() => _syncing = true);
    try {
      final schedule = await _service.getSchedule(
        location: prayerSettings.location,
        date: DateTime.now(),
      );
      if (mounted) setState(() => _schedule = schedule);
      notificationService.reschedule();
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _pickCity() async {
    String query = '';
    bool locating = false;
    final selected = await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = indonesiaCities.where((c) {
              final q = query.trim().toLowerCase();
              if (q.isEmpty) return true;
              return c.name.toLowerCase().contains(q) ||
                  c.province.toLowerCase().contains(q);
            }).toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.72,
              maxChildSize: 0.9,
              minChildSize: 0.45,
              builder: (_, scrollCtrl) => Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 16),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Icon(Icons.location_on,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 10),
                          Text(l10n.t('selectCity'),
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: locating
                              ? null
                              : () async {
                                  setModalState(() => locating = true);
                                  final pos = await LocationService()
                                      .getCurrentLocation();
                                  if (!ctx.mounted) return;
                                  setModalState(() => locating = false);
                                  if (pos == null) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              l10n.t('obLocationFailed'))),
                                    );
                                    return;
                                  }
                                  Navigator.pop(ctx, pos);
                                },
                          icon: locating
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.my_location),
                          label: Text(locating
                              ? l10n.t('obLocating')
                              : l10n.t('useGpsAnywhere')),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        onChanged: (v) => setModalState(() => query = v),
                        decoration: InputDecoration(
                          hintText: l10n.t('obSearchCity'),
                          prefixIcon: const Icon(Icons.search, size: 20),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollCtrl,
                        itemCount: filtered.length,
                        itemBuilder: (ctx, i) {
                          final c = filtered[i];
                          final active = !prayerSettings.location.isGps &&
                              c.name == prayerSettings.location.name;
                          return ListTile(
                            leading: Icon(
                              active
                                  ? Icons.check_circle
                                  : Icons.location_on_outlined,
                              color: active
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey.shade500,
                            ),
                            title: Text(c.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text(c.province,
                                style: const TextStyle(fontSize: 13)),
                            trailing: Text('UTC+${c.timezoneOffset}',
                                style: const TextStyle(
                                    color: SirajTheme.gold,
                                    fontWeight: FontWeight.w700)),
                            onTap: () => Navigator.pop(ctx, c),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (selected is IndonesiaCity) {
      await prayerSettings.setCity(selected);
    } else if (selected != null) {
      // Position from GPS
      await prayerSettings.setGpsLocation(
        latitude: selected.latitude as double,
        longitude: selected.longitude as double,
        label: l10n.t('gpsLocationLabel'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = prayerSettings.location;
    final now = _nowNotifier.value;
    final sky = sirajSkyGradientForSchedule(now, _schedule);

    return RefreshIndicator(
      onRefresh: _fetch,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          AppHeader(
            title: l10n.t('titlePrayer'),
            subtitle: '${_schedule.sourceLabel} • ${loc.label}',
            icon: Icons.mosque_outlined,
            gradient: sky,
          ),
          const SizedBox(height: 14),
          _citySelector(loc),
          const SizedBox(height: 14),
          // Hanya bagian hitung mundur & banner sensitif-waktu yang rebuild tiap detik!
          ValueListenableBuilder<DateTime>(
            valueListenable: _nowNotifier,
            builder: (context, tickNow, _) {
              final forbidden = _schedule.activeForbiddenWindow(tickNow);
              return Column(
                children: [
                  _nextPrayerCard(tickNow),
                  if (forbidden != null) ...[
                    const SizedBox(height: 12),
                    _forbiddenBanner(forbidden),
                  ],
                  if (IslamicEvents.isRamadhan(tickNow)) ...[
                    const SizedBox(height: 12),
                    _ramadhanBanner(tickNow),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          _dateInfo(),
          if (IslamicEvents.isFriday(now)) ...[
            const SizedBox(height: 12),
            _fridaySunnahBanner(),
          ],
          const SizedBox(height: 12),
          _nightAndForbiddenCard(),
          const SizedBox(height: 12),
          _quickLinksRow(),
          const SizedBox(height: 12),
          _dailyVerseCard(),
          const SizedBox(height: 20),
          _sectionTitle(l10n.t('scheduleToday')),
          const SizedBox(height: 12),
          ValueListenableBuilder<DateTime>(
            valueListenable: _nowNotifier,
            builder: (context, tickNow, _) => _prayerList(tickNow),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _citySelector(PrayerLocation loc) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        onTap: _pickCity,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(loc.isGps ? Icons.my_location : Icons.location_on,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15.5)),
                    Text(
                      '${_schedule.sourceLabel} • ${loc.zoneAbbr}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.58),
                      ),
                    ),
                  ],
                ),
              ),
              if (_syncing)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              const Icon(Icons.keyboard_arrow_down, color: SirajTheme.gold),
            ],
          ),
        ),
      ),
    );
  }

  double _progressToNext(PrayerEntry? next, DateTime now) {
    if (next == null) return 1;
    final prayers =
        _schedule.entries.where((e) => e.isPrayer).toList(growable: false);
    final idx = prayers.indexWhere((e) => e.name == next.name);
    final prev = idx <= 0
        ? _schedule.isha.subtract(const Duration(days: 1))
        : prayers[idx - 1].time;
    final total = next.time.difference(prev).inSeconds;
    if (total <= 0) return 0;
    return (now.difference(prev).inSeconds / total).clamp(0.0, 1.0);
  }

  Widget _nextPrayerCard(DateTime now) {
    final next = _schedule.nextPrayer(now);
    final progress = _progressToNext(next, now);
    final zone = prayerSettings.location.zoneAbbr;
    final String label;
    final String timeLabel;
    final String countdown;

    if (next == null) {
      final tomorrowSubuh = _service
          .getOfflineSchedule(
            location: prayerSettings.location,
            date: now.add(const Duration(days: 1)),
          )
          .fajr;
      label = 'Subuh';
      timeLabel =
          '${tomorrowSubuh.hour.toString().padLeft(2, '0')}:${tomorrowSubuh.minute.toString().padLeft(2, '0')}';
      countdown = _formatDuration(tomorrowSubuh.difference(now));
    } else {
      label = next.name;
      timeLabel = next.formattedTime();
      countdown = _formatDuration(next.time.difference(now));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          gradient: sirajSkyGradientForSchedule(now, _schedule),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.4)),
          boxShadow: [
            BoxShadow(
              color: SirajTheme.emerald.withValues(alpha: 0.25),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              const Positioned.fill(child: IslamicPattern()),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.access_time_filled,
                            color: SirajTheme.goldSoft, size: 19),
                        const SizedBox(width: 8),
                        Text(
                          l10n.t('nextPrayerLabel'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$timeLabel $zone',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _countdownRing(progress),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.t('countdownToPrayer'),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                countdown,
                                style: const TextStyle(
                                  color: SirajTheme.goldSoft,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 5,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.18),
                                  valueColor: const AlwaysStoppedAnimation(
                                      SirajTheme.goldSoft),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _forbiddenBanner(ForbiddenPrayerWindow w) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: [
            const Icon(Icons.do_not_disturb_on_outlined,
                color: Color(0xFFD32F2F), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.t('forbiddenNowTitle')} (${w.rangeLabel()})',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFB71C1C),
                    ),
                  ),
                  Text(
                    w.note,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fridaySunnahBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_awesome,
                color: Theme.of(context).colorScheme.primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('fridayTitle'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.t('fridaySunnahNote'),
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Kartu Sepertiga Malam Terakhir & 3 Waktu Terlarang Shalat.
  Widget _nightAndForbiddenCard() {
    final zone = prayerSettings.location.zoneAbbr;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(Icons.nights_stay,
                      size: 19, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.t('lastThirdNightTitle'),
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        l10n.t('lastThirdNightDesc'),
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.58),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${_schedule.formattedLastThird()} $zone',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: SirajTheme.gold,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.info_outline,
                    size: 15, color: SirajTheme.gold),
                const SizedBox(width: 6),
                Text(
                  l10n.t('forbiddenTimesHeader'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < _schedule.forbiddenWindows.length; i++) ...[
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _schedule.forbiddenWindows[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.72),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _schedule.forbiddenWindows[i].rangeLabel(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFC62828),
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < _schedule.forbiddenWindows.length - 1)
                    const SizedBox(width: 6),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Dua pintasan kompak bersebelahan (Kalender Hijriyah & Sifat Shalat Nabi)
  /// untuk meminimalkan scrolling vertikal.
  Widget _quickLinksRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _quickCard(
              icon: Icons.calendar_month,
              title: l10n.t('calendarShortTitle'),
              subtitle: l10n.t('calendarShortDesc'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CalendarScreen()),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _quickCard(
              icon: Icons.self_improvement,
              title: l10n.t('sifatEntryTitle'),
              subtitle: l10n.t('sifatEntrySubtitle'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SifatShalatScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon,
                    color: Theme.of(context).colorScheme.primary, size: 22),
                const Spacer(),
                const Icon(Icons.chevron_right,
                    color: SirajTheme.gold, size: 18),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.58),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------- Ayat hari ini
  final GlobalKey _verseKey = GlobalKey();
  bool _sharing = false;

  Widget _dailyVerseCard() {
    final verse = dailyVerseFor(_nowNotifier.value);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: RepaintBoundary(
        key: _verseKey,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF06231B), Color(0xFF0E4A3A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border:
                Border.all(color: SirajTheme.gold.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome,
                      color: SirajTheme.goldSoft, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    l10n.t('dailyVerse').toUpperCase(),
                    style: const TextStyle(
                      color: SirajTheme.goldSoft,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _sharing ? null : _shareVerse,
                    child: Icon(
                      _sharing ? Icons.hourglass_top : Icons.share_outlined,
                      color: Colors.white.withValues(alpha: 0.78),
                      size: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                verse.arabic,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 24,
                  height: 1.9,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '"${verse.translation}"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  fontStyle: FontStyle.italic,
                  color: Colors.white.withValues(alpha: 0.88),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                        color: SirajTheme.gold, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    verse.reference,
                    style: const TextStyle(
                      color: SirajTheme.goldSoft,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                        color: SirajTheme.gold, shape: BoxShape.circle),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'TAQWA',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 3,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.42),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareVerse() async {
    setState(() => _sharing = true);
    try {
      final boundary = _verseKey.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ayat_hari_ini.png');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      final verse = dailyVerseFor(_nowNotifier.value);
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path)],
        text: '${verse.reference} — dibagikan dari aplikasi Taqwa',
      ));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Widget _countdownRing(double progress) {
    return SizedBox(
      width: 68,
      height: 68,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            strokeWidth: 5.5,
            strokeCap: StrokeCap.round,
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            valueColor: const AlwaysStoppedAnimation(SirajTheme.goldSoft),
          ),
          Text(
            '${(progress * 100).round()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ramadhanBanner(DateTime now) {
    final maghrib = _schedule.maghrib;
    final beforeIftar = now.isBefore(maghrib);
    final lastTen = IslamicEvents.isLastTenRamadhan(now);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8A6A1F), Color(0xFFC9A227)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: SirajTheme.gold.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.nightlight_round, color: Colors.white, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lastTen
                        ? l10n.t('ramadhanLastTen')
                        : l10n.t('ramadhanKareem'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    beforeIftar
                        ? l10n.t('iftarIn')
                        : l10n.t('maghribPassed'),
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 13),
                  ),
                ],
              ),
            ),
            if (beforeIftar)
              Text(
                _formatDuration(maghrib.difference(now)),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: [
          Expanded(child: _ornamentLine()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4),
            ),
          ),
          Expanded(child: _ornamentLine()),
        ],
      ),
    );
  }

  Widget _ornamentLine() {
    return Container(
      height: 1.2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            SirajTheme.gold.withValues(alpha: 0.8),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _dateInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _dateChip(
              Icons.event_outlined,
              _schedule.formattedGregorian(),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _dateChip(
              Icons.nights_stay_outlined,
              '${hijriOf(_schedule.dateGregorian).label} H',
              accent: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateChip(IconData icon, String text, {bool accent = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: accent
            ? SirajTheme.gold.withValues(alpha: 0.12)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent
              ? SirajTheme.gold.withValues(alpha: 0.4)
              : SirajTheme.gold.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(icon,
              size: 17,
              color: accent
                  ? SirajTheme.gold
                  : Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style:
                  const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _prayerList(DateTime now) {
    final entries = _schedule.entries;
    final nextName = _schedule.nextPrayer(now)?.name;
    final zone = prayerSettings.location.zoneAbbr;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: List.generate(entries.length, (i) {
          final e = entries[i];
          final isNext = nextName == e.name;
          return Padding(
            padding: EdgeInsets.only(bottom: i == entries.length - 1 ? 0 : 10),
            child: _prayerRow(e, isNext, zone),
          );
        }),
      ),
    );
  }

  Widget _prayerRow(PrayerEntry e, bool isNext, String zone) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isNext
            ? primary.withValues(alpha: 0.10)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isNext
              ? primary.withValues(alpha: 0.55)
              : SirajTheme.gold.withValues(alpha: 0.2),
          width: isNext ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color:
                  isNext ? primary : SirajTheme.gold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(e.icon,
                color: isNext ? Colors.white : SirajTheme.gold, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isNext ? FontWeight.w800 : FontWeight.w700,
                    color: isNext ? sirajAccent(context) : null,
                  ),
                ),
                if (!e.isPrayer)
                  Text(
                    _nonPrayerNote(e.name),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.55),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '${e.formattedTime()} $zone',
            style: TextStyle(
              fontSize: 17.5,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: isNext ? sirajAccent(context) : null,
            ),
          ),
        ],
      ),
    );
  }

  String _nonPrayerNote(String name) {
    switch (name) {
      case 'Imsak':
        return l10n.t('imsakNote');
      case 'Terbit':
        return l10n.t('sunriseNote');
      case 'Dhuha':
        return l10n.t('dhuhaNote');
      default:
        return l10n.t('notPrayerTime');
    }
  }

  String _formatDuration(Duration d) {
    if (d.isNegative) return '00:00:00';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

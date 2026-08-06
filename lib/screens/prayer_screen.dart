import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_theme.dart';
import '../data/daily_verses.dart';
import '../data/indonesia_cities.dart';
import '../data/islamic_events.dart';
import '../l10n/app_strings.dart';
import '../models/prayer_times.dart';
import '../services/notification_service.dart';
import '../services/prayer_service.dart';
import '../widgets/app_header.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/skeleton.dart';
import 'calendar_screen.dart';
import 'sifat_shalat_screen.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  final PrayerService _service = PrayerService();
  IndonesiaCity _city = defaultCity;
  PrayerSchedule? _schedule;
  bool _loading = true;
  String? _error;
  Timer? _ticker;
  DateTime _now = DateTime.now();

  static const _cityKey = 'siraj_selected_city';

  @override
  void initState() {
    super.initState();
    _loadSavedCity().then((_) => _fetch());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _loadSavedCity() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_cityKey);
    if (name != null) {
      final match = indonesiaCities.where((c) => c.name == name);
      if (match.isNotEmpty) _city = match.first;
    }
  }

  Future<void> _saveCity(IndonesiaCity city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cityKey, city.name);
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final schedule =
          await _service.getSchedule(city: _city, date: DateTime.now());
      if (mounted) setState(() => _schedule = schedule);
      // Perbarui jadwal notifikasi adzan (bila aktif) dengan data terbaru.
      notificationService.reschedule();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickCity() async {
    final selected = await showModalBottomSheet<IndonesiaCity>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.only(top: 12, bottom: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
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
                    const Icon(Icons.location_city, color: SirajTheme.emerald),
                    const SizedBox(width: 10),
                    Text(l10n.t('selectCity'),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const Divider(height: 20),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: indonesiaCities.length,
                  itemBuilder: (context, i) {
                    final c = indonesiaCities[i];
                    final active = c.name == _city.name;
                    return ListTile(
                      leading: Icon(
                        active ? Icons.check_circle : Icons.location_on_outlined,
                        color: active ? SirajTheme.emerald : Colors.grey.shade500,
                      ),
                      title: Text(c.name),
                      subtitle: Text(c.province, style: const TextStyle(fontSize: 13.5)),
                      trailing: Text('UTC+${c.timezoneOffset}',
                          style: const TextStyle(
                              color: SirajTheme.gold,
                              fontWeight: FontWeight.w600)),
                      onTap: () => Navigator.pop(context, c),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
    if (selected != null && selected.name != _city.name) {
      setState(() => _city = selected);
      _saveCity(selected);
      _fetch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _fetch,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          AppHeader(
            title: l10n.t('titlePrayer'),
            subtitle: '${l10n.t('prayerSubtitle')} • ${_city.label}',
            icon: Icons.mosque_outlined,
            gradient: sirajSkyGradient(_now),
          ),
          const SizedBox(height: 16),
          _citySelector(),
          if (_schedule?.fromCache ?? false) ...[
            const SizedBox(height: 8),
            _offlineChip(),
          ],
          const SizedBox(height: 16),
          if (_loading)
            const _LoadingState()
          else if (_error != null)
            _ErrorState(message: _error!, onRetry: _fetch)
          else ...[
            _nextPrayerCard(),
            const SizedBox(height: 16),
            _dateInfo(),
            if (IslamicEvents.isRamadhan(_now)) ...[
              const SizedBox(height: 12),
              _ramadhanBanner(),
            ],
            const SizedBox(height: 12),
            _calendarEntry(),
            const SizedBox(height: 12),
            _sifatShalatEntry(),
            const SizedBox(height: 12),
            _dailyVerseCard(),
            const SizedBox(height: 20),
            _sectionTitle(l10n.t('scheduleToday')),
            const SizedBox(height: 12),
            _prayerList(),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _citySelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        onTap: _pickCity,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.location_on,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_city.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    Text(l10n.t('cityZoneNote'),
                        style: TextStyle(
                            fontSize: 13.5,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.55))),
                  ],
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, color: SirajTheme.gold),
            ],
          ),
        ),
      ),
    );
  }

  double _progressToNext(PrayerEntry? next) {
    if (next == null) return 1;
    final prayers =
        _schedule!.entries.where((e) => e.isPrayer).toList(growable: false);
    final idx = prayers.indexWhere((e) => e.name == next.name);
    final prev = idx <= 0
        ? _schedule!.isha.subtract(const Duration(days: 1))
        : prayers[idx - 1].time;
    final total = next.time.difference(prev).inSeconds;
    if (total <= 0) return 0;
    return (_now.difference(prev).inSeconds / total).clamp(0.0, 1.0);
  }

  Widget _nextPrayerCard() {
    final next = _schedule!.nextPrayer(_now);
    final progress = _progressToNext(next);
    final String label;
    final String timeLabel;
    final String countdown;
    if (next == null) {
      final ishaEntry =
          _schedule!.entries.firstWhere((e) => e.name == 'Isya');
      label = 'Isya';
      timeLabel = ishaEntry.formattedTime();
      countdown = 'Menuju Subuh berikutnya';
    } else {
      label = next.name;
      timeLabel = next.formattedTime();
      final diff = next.time.difference(_now);
      countdown = _formatDuration(diff);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          gradient: sirajSkyGradient(_now),
          borderRadius: BorderRadius.circular(24),
          border:
              Border.all(color: SirajTheme.gold.withValues(alpha: 0.4)),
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
                            color: SirajTheme.goldSoft, size: 20),
                        const SizedBox(width: 8),
                        Text('Shalat Berikutnya',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 15,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(label,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('$timeLabel ${_zoneLabel()}',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 17.5,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _countdownRing(progress),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text('Menuju shalat',
                                  style: TextStyle(
                                      color: Colors.white
                                          .withValues(alpha: 0.8),
                                      fontSize: 14.5)),
                              const SizedBox(height: 3),
                              Text(countdown,
                                  style: const TextStyle(
                                      color: SirajTheme.goldSoft,
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: [
                                        FontFeature.tabularFigures()
                                      ])),
                              const SizedBox(height: 2),
                              Text(
                                next == null
                                    ? 'Semua jadwal hari ini telah lewat'
                                    : '${(progress * 100).round()}% waktu menuju $label telah berlalu',
                                style: TextStyle(
                                    color: Colors.white
                                        .withValues(alpha: 0.72),
                                    fontSize: 13),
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

  // --------------------------------------------------------- Ayat hari ini
  final GlobalKey _verseKey = GlobalKey();
  bool _sharing = false;

  /// Kartu ayat harian — sekaligus kanvas yang ditangkap menjadi gambar
  /// saat dibagikan (RepaintBoundary, pixelRatio 3x).
  Widget _dailyVerseCard() {
    final verse = dailyVerseFor(_now);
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
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const Spacer(),
                  // Tombol bagikan — disembunyikan dari gambar hasil share
                  // dengan mengecualikannya saat capture? Tidak: tombol kecil
                  // ini ikut tergambar, jadi dibuat sangat subtle.
                  GestureDetector(
                    onTap: _sharing ? null : _shareVerse,
                    child: Icon(
                      _sharing ? Icons.hourglass_top : Icons.share_outlined,
                      color: Colors.white.withValues(alpha: 0.75),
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
                  color: Colors.white.withValues(alpha: 0.85),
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
                'Taqwa',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  letterSpacing: 3,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tangkap kartu ayat menjadi PNG lalu buka lembar share Android.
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
      final verse = dailyVerseFor(_now);
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path)],
        text: '${verse.reference} — dibagikan dari aplikasi Taqwa',
      ));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Widget _offlineChip() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.cloud_off,
            size: 14,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.5)),
        const SizedBox(width: 6),
        Text(
          l10n.t('offlineData'),
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  /// Ring progres menuju waktu shalat berikutnya.
  Widget _countdownRing(double progress) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            strokeWidth: 5.5,
            strokeCap: StrokeCap.round,
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            valueColor:
                const AlwaysStoppedAnimation(SirajTheme.goldSoft),
          ),
          Text(
            '${(progress * 100).round()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  /// Banner musiman Ramadhan: hitung mundur menuju berbuka.
  Widget _ramadhanBanner() {
    final maghrib = _schedule!.maghrib;
    final beforeIftar = _now.isBefore(maghrib);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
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
            const Icon(Icons.nightlight_round,
                color: Colors.white, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('ramadhanKareem'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    beforeIftar
                        ? l10n.t('iftarIn')
                        : l10n.t('maghribPassed'),
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13.5),
                  ),
                ],
              ),
            ),
            if (beforeIftar)
              Text(
                _formatDuration(maghrib.difference(_now)),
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
          Expanded(child: _dateChip(Icons.event_outlined, _schedule!.formattedGregorian())),
          const SizedBox(width: 10),
          Expanded(
            child: _dateChip(
                Icons.nights_stay_outlined,
                '${_schedule!.dateHijri} H',
                accent: true),
          ),
        ],
      ),
    );
  }

  Widget _calendarEntry() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CalendarScreen()),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border:
                Border.all(color: SirajTheme.gold.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_month,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.t('calendarEntryTitle'),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(
                      l10n.t('calendarEntrySubtitle'),
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: SirajTheme.gold),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sifatShalatEntry() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SifatShalatScreen()),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border:
                Border.all(color: SirajTheme.gold.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.self_improvement,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.t('sifatEntryTitle'),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(
                      l10n.t('sifatEntrySubtitle'),
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: SirajTheme.gold),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dateChip(IconData icon, String text, {bool accent = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
              size: 18,
              color: accent
                  ? SirajTheme.gold
                  : Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  Widget _prayerList() {
    final entries = _schedule!.entries;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: List.generate(entries.length, (i) {
          final e = entries[i];
          final isNext = _schedule!.nextPrayer(_now)?.name == e.name;
          return Padding(
            padding: EdgeInsets.only(bottom: i == entries.length - 1 ? 0 : 10),
            child: _prayerRow(e, isNext),
          );
        }),
      ),
    );
  }

  Widget _prayerRow(PrayerEntry e, bool isNext) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: isNext
            ? SirajTheme.emerald.withValues(alpha: 0.10)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isNext
              ? SirajTheme.emerald.withValues(alpha: 0.5)
              : SirajTheme.gold.withValues(alpha: 0.2),
          width: isNext ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: isNext
                  ? SirajTheme.emerald
                  : SirajTheme.gold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(e.icon,
                color: isNext ? Colors.white : SirajTheme.gold, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.name,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: isNext ? FontWeight.w800 : FontWeight.w700,
                        color: isNext ? sirajAccent(context) : null)),
                if (!e.isPrayer)
                  Text(_nonPrayerNote(e.name),
                      style: TextStyle(
                          fontSize: 12.5,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5))),
              ],
            ),
          ),
          Text('${e.formattedTime()} ${_zoneAbbr()}',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: isNext ? sirajAccent(context) : null)),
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

  String _zoneLabel() {
    switch (_city.timezoneOffset) {
      case 8:
        return 'WITA';
      case 9:
        return 'WIT';
      default:
        return 'WIB';
    }
  }

  String _zoneAbbr() => _zoneLabel();

  String _formatDuration(Duration d) {
    if (d.isNegative) return '00:00:00';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        children: [
          ShimmerBox(height: 210, radius: 24),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: ShimmerBox(height: 52, radius: 14)),
              SizedBox(width: 10),
              Expanded(child: ShimmerBox(height: 52, radius: 14)),
            ],
          ),
          SizedBox(height: 20),
          ShimmerBox(height: 18, radius: 9),
          SizedBox(height: 14),
          ShimmerBox(height: 64, radius: 16),
          SizedBox(height: 10),
          ShimmerBox(height: 64, radius: 16),
          SizedBox(height: 10),
          ShimmerBox(height: 64, radius: 16),
          SizedBox(height: 10),
          ShimmerBox(height: 64, radius: 16),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Icon(Icons.cloud_off, size: 48, color: SirajTheme.gold),
          const SizedBox(height: 14),
          Text(l10n.t('loadFailed'),
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          Text(l10n.t('checkConnection'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6))),
          const SizedBox(height: 18),
          FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.t('retry'))),
        ],
      ),
    );
  }
}

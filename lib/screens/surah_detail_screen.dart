import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../app_theme.dart';
import '../data/quran_meta.dart';
import '../l10n/app_strings.dart';
import '../models/surah.dart';
import '../services/app_database.dart';
import '../services/bookmark_service.dart';
import '../services/prayer_settings_controller.dart';
import '../services/quran_service.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/skeleton.dart';

class SurahDetailScreen extends StatefulWidget {
  const SurahDetailScreen({
    super.key,
    required this.surah,
    this.initialAyah,
    this.allSurahs,
  });

  final Surah surah;
  final int? initialAyah;
  final List<Surah>? allSurahs;

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  final QuranService _service = QuranService();
  final ItemScrollController _scrollCtrl = ItemScrollController();
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<void>? _completeSub;

  List<Ayah>? _ayahs;
  bool _loading = true;
  bool _fromCache = false;
  String? _error;

  /// 0 = Lengkap (latin+terjemah+tafsir), 1 = Mode Baca (Arab saja),
  /// 2 = Mushaf (halaman Arab menyatu).
  int _viewMode = 0;

  // Tafsir multi-sumber (Wajiz ID, Ibnu Katsir EN, As-Sa'di AR).
  TafsirSource _tafsirSource = TafsirSource.wajiz;
  final Map<TafsirSource, Map<int, String>> _tafsirCache = {};
  bool _tafsirLoading = false;
  bool _tafsirFailed = false;
  final Set<int> _tafsirOpen = {};

  // Audio Murottal Qari Ahlussunnah (murni tilawah, tanpa musik).
  QariOption _qari = qariOptions.first;
  int? _playingAyah;
  bool _isPlaying = false;
  bool _audioLoading = false;
  int _repeatCount = 1; // 1 = normal, 3 = ulang 3x, 0 = ulang terus (hafalan)
  int _currentRepeatDone = 0;

  // Catat tilawah per sesi agar tidak terhitung ganda.
  final Set<int> _recordedAyahs = {};

  bool get _showBismillah =>
      widget.surah.number != 1 && widget.surah.number != 9;

  @override
  void initState() {
    super.initState();
    prayerSettings.addListener(_onPrefsChanged);
    _completeSub = _player.onPlayerComplete.listen((_) => _onAyahFinished());
    _load();
  }

  @override
  void dispose() {
    _completeSub?.cancel();
    _player.dispose();
    prayerSettings.removeListener(_onPrefsChanged);
    super.dispose();
  }

  void _onPrefsChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _service.getAyahs(widget.surah.number);
      if (mounted) {
        setState(() {
          _ayahs = res.items;
          _fromCache = res.fromCache;
        });
        _jumpToInitial();
        _logSurahOpened();
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _logSurahOpened() async {
    final ayahs = _ayahs;
    if (ayahs == null || ayahs.isEmpty) return;
    final now = DateTime.now();
    final key =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final count = ayahs.length.clamp(1, 10);
    if (_recordedAyahs.add(widget.surah.number)) {
      try {
        await AppDatabase.instance
            .addAyahsRead(key, count, widget.surah.number, widget.initialAyah ?? 1);
      } catch (_) {}
    }
  }

  void _jumpToInitial() {
    final target = widget.initialAyah;
    if (target == null || target < 1) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.isAttached) {
        _scrollCtrl.jumpTo(
          index: target - 1 + (_showBismillah ? 1 : 0),
          alignment: 0.06,
        );
      }
    });
  }

  // ----------------------------------------------------------------- Murottal
  Future<void> _playAyah(int ayahNumber) async {
    if (_playingAyah == ayahNumber && _isPlaying) {
      await _player.pause();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }
    if (_playingAyah == ayahNumber && !_isPlaying) {
      await _player.resume();
      if (mounted) setState(() => _isPlaying = true);
      return;
    }

    setState(() {
      _playingAyah = ayahNumber;
      _audioLoading = true;
      _currentRepeatDone = 0;
    });
    try {
      final url = _qari.ayahAudioUrl(widget.surah.number, ayahNumber);
      await _player.stop();
      await _player.play(UrlSource(url));
      if (mounted) {
        setState(() {
          _isPlaying = true;
          _audioLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _audioLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.t('audioFailed'))),
        );
      }
    }
  }

  Future<void> _onAyahFinished() async {
    final current = _playingAyah;
    final ayahs = _ayahs;
    if (current == null || ayahs == null || !mounted) return;

    if (_repeatCount == 0) {
      // Ulang terus-menerus (mode hafalan).
      await _player.play(
        UrlSource(_qari.ayahAudioUrl(widget.surah.number, current)),
      );
      return;
    }

    _currentRepeatDone++;
    if (_currentRepeatDone < _repeatCount) {
      await _player.play(
        UrlSource(_qari.ayahAudioUrl(widget.surah.number, current)),
      );
      return;
    }

    // Lanjut otomatis ke ayat berikutnya.
    if (current < ayahs.length) {
      await _playAyah(current + 1);
      if (_scrollCtrl.isAttached && _viewMode != 2) {
        _scrollCtrl.scrollTo(
          index: current + (_showBismillah ? 1 : 0),
          duration: const Duration(milliseconds: 350),
          alignment: 0.1,
        );
      }
    } else {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _playingAyah = null;
        });
      }
    }
  }

  Future<void> _stopAudio() async {
    await _player.stop();
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _playingAyah = null;
        _audioLoading = false;
      });
    }
  }

  void _cycleRepeat() {
    setState(() {
      _repeatCount = switch (_repeatCount) {
        1 => 3,
        3 => 0,
        _ => 1,
      };
    });
  }

  void _openQariPicker() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              l10n.t('selectQari'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            for (final q in qariOptions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  q.id == _qari.id
                      ? Icons.check_circle
                      : Icons.record_voice_over_outlined,
                  color: q.id == _qari.id
                      ? Theme.of(context).colorScheme.primary
                      : SirajTheme.gold,
                ),
                title: Text(q.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(q.subtitle, style: const TextStyle(fontSize: 13)),
                onTap: () {
                  setState(() => _qari = q);
                  Navigator.pop(ctx);
                  if (_playingAyah != null) {
                    final target = _playingAyah!;
                    _playingAyah = null;
                    _playAyah(target);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  void _openTypographySheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => AnimatedBuilder(
        animation: prayerSettings,
        builder: (ctx, _) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                l10n.t('readingDisplay'),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(l10n.t('arabicFontSize'),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text('${prayerSettings.arabicFontSize.round()} pt',
                      style: const TextStyle(
                          color: SirajTheme.gold, fontWeight: FontWeight.w800)),
                ],
              ),
              Slider(
                value: prayerSettings.arabicFontSize,
                min: 20,
                max: 38,
                divisions: 9,
                onChanged: prayerSettings.setArabicFontSize,
              ),
              Row(
                children: [
                  Text(l10n.t('translationFontSize'),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text('${prayerSettings.translationFontSize.round()} pt',
                      style: const TextStyle(
                          color: SirajTheme.gold, fontWeight: FontWeight.w800)),
                ],
              ),
              Slider(
                value: prayerSettings.translationFontSize,
                min: 12,
                max: 20,
                divisions: 8,
                onChanged: prayerSettings.setTranslationFontSize,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.t('mushafWarmPaper'),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(l10n.t('mushafWarmPaperDesc'),
                    style: const TextStyle(fontSize: 12.5)),
                value: prayerSettings.mushafWarmPaper,
                activeThumbColor: SirajTheme.gold,
                onChanged: prayerSettings.setMushafWarmPaper,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _toggleBookmark(Ayah a) async {
    final saved = bookmarkService.isSaved(widget.surah.number, a.numberInSurah);
    if (saved) {
      await bookmarkService.remove(widget.surah.number, a.numberInSurah);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.t('bookmarkRemoved'))),
        );
      }
    } else {
      await bookmarkService.save(
        surah: widget.surah.number,
        ayah: a.numberInSurah,
        name: widget.surah.nameLatin,
      );
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.t('bookmarkSavedPrefix')} ${widget.surah.nameLatin} ${l10n.t('verse')} ${a.numberInSurah}',
            ),
          ),
        );
      }
    }
  }

  // ------------------------------------------------------------------ Tafsir
  Future<void> _toggleTafsir(int ayahNumber) async {
    if (_tafsirOpen.contains(ayahNumber)) {
      setState(() => _tafsirOpen.remove(ayahNumber));
      return;
    }
    setState(() => _tafsirOpen.add(ayahNumber));
    await _ensureTafsir(_tafsirSource);
  }

  Future<void> _switchTafsirSource(TafsirSource src) async {
    if (_tafsirSource == src) return;
    setState(() {
      _tafsirSource = src;
      _tafsirFailed = false;
    });
    await _ensureTafsir(src);
  }

  Future<void> _ensureTafsir(TafsirSource src) async {
    if (_tafsirCache.containsKey(src) || _tafsirLoading) return;
    setState(() {
      _tafsirLoading = true;
      _tafsirFailed = false;
    });
    try {
      final res = await _service.getTafsir(widget.surah.number, source: src);
      if (mounted) setState(() => _tafsirCache[src] = res.items);
    } catch (_) {
      if (mounted) setState(() => _tafsirFailed = true);
    } finally {
      if (mounted) setState(() => _tafsirLoading = false);
    }
  }

  Surah? get _nextSurah {
    final all = widget.allSurahs;
    if (all == null || widget.surah.number >= 114) return null;
    final match = all.where((s) => s.number == widget.surah.number + 1);
    return match.isEmpty ? null : match.first;
  }

  Surah? get _prevSurah {
    final all = widget.allSurahs;
    if (all == null || widget.surah.number <= 1) return null;
    final match = all.where((s) => s.number == widget.surah.number - 1);
    return match.isEmpty ? null : match.first;
  }

  void _goTo(Surah s) {
    _stopAudio();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            SurahDetailScreen(surah: s, allSurahs: widget.allSurahs),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final offset = _showBismillah ? 1 : 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mushafBg = _viewMode == 2 && prayerSettings.mushafWarmPaper && !isDark
        ? const Color(0xFFF6EFDE)
        : null;

    return Scaffold(
      backgroundColor: mushafBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _header(),
            if (_fromCache && !_loading && _error == null) _offlineBanner(),
            Expanded(
              child: _loading
                  ? _skeletonList()
                  : _error != null
                      ? _errorView()
                      : _viewMode == 2
                          ? _mushafView()
                          : ScrollablePositionedList.builder(
                              itemScrollController: _scrollCtrl,
                              padding:
                                  const EdgeInsets.fromLTRB(16, 10, 16, 28),
                              itemCount: _ayahs!.length + offset + 1,
                              itemBuilder: (context, i) {
                                if (_showBismillah && i == 0) {
                                  return _bismillah();
                                }
                                if (i == _ayahs!.length + offset) {
                                  return _endNavigator();
                                }
                                return _ayahTile(_ayahs![i - offset]);
                              },
                            ),
            ),
            if (_playingAyah != null) _audioBar(),
          ],
        ),
      ),
    );
  }

  Widget _audioBar() {
    final primary = Theme.of(context).colorScheme.primary;
    final repeatLabel = switch (_repeatCount) {
      3 => '3×',
      0 => '∞',
      _ => '1×',
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        border: Border(
          top: BorderSide(color: SirajTheme.gold.withValues(alpha: 0.45)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            GestureDetector(
              onTap: _openQariPicker,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.record_voice_over, color: primary, size: 19),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: _openQariPicker,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${widget.surah.nameLatin} : $_playingAyah',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _qari.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TextButton(
              onPressed: _cycleRepeat,
              style: TextButton.styleFrom(
                minimumSize: const Size(38, 36),
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: Text(
                repeatLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: SirajTheme.gold,
                ),
              ),
            ),
            if (_audioLoading)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                ),
              )
            else
              IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                  color: primary,
                  size: 32,
                ),
                onPressed: () => _playAyah(_playingAyah!),
              ),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: _stopAudio,
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      decoration: BoxDecoration(
        gradient: sirajHeaderGradient(context),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        child: Stack(
          children: [
            const Positioned.fill(child: IslamicPattern()),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 12, 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: l10n.t('selectQari'),
                          icon: const Icon(Icons.headphones_outlined,
                              color: Colors.white),
                          onPressed: _openQariPicker,
                        ),
                        IconButton(
                          tooltip: l10n.t('readingDisplay'),
                          icon: const Icon(Icons.format_size,
                              color: Colors.white),
                          onPressed: _openTypographySheet,
                        ),
                        const SizedBox(width: 4),
                        _modeToggle(),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Hero(
                      tag: 'surah_name_${widget.surah.number}',
                      child: Material(
                        type: MaterialType.transparency,
                        child: Text(widget.surah.nameLatin,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.surah.revelationLabel} • ${widget.surah.numberOfAyahs} ${l10n.t('verse')}'
                      '${widget.surah.englishTranslation.isNotEmpty ? ' • ${widget.surah.englishTranslation}' : ''}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13.5),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.surah.nameArabic,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: SirajTheme.goldSoft,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const GoldOrnament(width: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeToggle() {
    final (String label, IconData icon) = switch (_viewMode) {
      0 => (l10n.t('readMode'), Icons.menu_book_outlined),
      1 => (l10n.t('mushafMode'), Icons.auto_stories_outlined),
      _ => (l10n.t('fullMode'), Icons.chrome_reader_mode_outlined),
    };
    final active = _viewMode != 0;
    return GestureDetector(
      onTap: () => setState(() => _viewMode = (_viewMode + 1) % 3),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active ? SirajTheme.gold : Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? SirajTheme.gold
                : Colors.white.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: active ? const Color(0xFF3A2E10) : Colors.white,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: active ? const Color(0xFF3A2E10) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _skeletonList() {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        for (var i = 0; i < 4; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ShimmerBox(height: 22, radius: 10),
                SizedBox(height: 10),
                ShimmerBox(height: 22, width: 220, radius: 10),
                SizedBox(height: 14),
                ShimmerBox(height: 12, radius: 6),
                SizedBox(height: 8),
                ShimmerBox(height: 12, width: 260, radius: 6),
              ],
            ),
          ),
      ],
    );
  }

  Widget _mushafView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 32),
      children: [
        if (_showBismillah) _bismillah(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.4)),
          ),
          child: RichText(
            textAlign: TextAlign.justify,
            textDirection: TextDirection.rtl,
            text: TextSpan(
              style: sirajArabicStyle(
                context,
                size: prayerSettings.arabicFontSize + 1,
                height: 2.35,
              ),
              children: [
                for (final a in _ayahs!) ...[
                  TextSpan(text: a.arabic),
                  const TextSpan(text: ' '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: _AyahBadge(number: a.numberInSurah),
                  ),
                  const TextSpan(text: ' '),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        _endNavigator(),
      ],
    );
  }

  Widget _offlineBanner() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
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
      ),
    );
  }

  Widget _bismillah() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text(
            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
            textDirection: TextDirection.rtl,
            style: sirajArabicStyle(context, size: 30, height: 1.8),
          ),
          const SizedBox(height: 10),
          const GoldOrnament(width: 60),
        ],
      ),
    );
  }

  Widget _ayahTile(Ayah a) {
    final saved = bookmarkService.isSaved(widget.surah.number, a.numberInSurah);
    final tafsirOpen = _tafsirOpen.contains(a.numberInSurah);
    final sajdah = isSajdahAyah(widget.surah.number, a.numberInSurah);
    final playingThis = _playingAyah == a.numberInSurah && _isPlaying;
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: playingThis
            ? primary.withValues(alpha: 0.08)
            : saved
                ? SirajTheme.gold.withValues(alpha: 0.08)
                : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: playingThis
              ? primary
              : saved
                  ? SirajTheme.gold.withValues(alpha: 0.8)
                  : SirajTheme.gold.withValues(alpha: 0.22),
          width: (playingThis || saved) ? 1.8 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (saved)
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: SirajTheme.gold.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    l10n.t('bookmarkSection'),
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: SirajTheme.gold,
                    ),
                  ),
                ),
              if (sajdah)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mosque, size: 11, color: primary),
                      const SizedBox(width: 4),
                      Text(
                        'AYAT SAJDAH',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              InkWell(
                onTap: () => _playAyah(a.numberInSurah),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    playingThis
                        ? Icons.pause_circle_outline
                        : Icons.play_circle_outline,
                    color: playingThis ? primary : SirajTheme.gold,
                    size: 22,
                  ),
                ),
              ),
              if (_viewMode == 0)
                InkWell(
                  onTap: () => _toggleTafsir(a.numberInSurah),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      tafsirOpen
                          ? Icons.library_books
                          : Icons.library_books_outlined,
                      color: tafsirOpen ? primary : SirajTheme.gold,
                      size: 21,
                    ),
                  ),
                ),
              InkWell(
                onTap: () => _toggleBookmark(a),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    saved ? Icons.bookmark : Icons.bookmark_border,
                    color: SirajTheme.gold,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RichText(
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            text: TextSpan(
              style: sirajArabicStyle(
                context,
                size: _viewMode == 1
                    ? prayerSettings.arabicFontSize + 3
                    : prayerSettings.arabicFontSize,
                height: 2.2,
              ),
              children: [
                TextSpan(text: a.arabic),
                const TextSpan(text: ' '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: _AyahBadge(number: a.numberInSurah),
                ),
              ],
            ),
          ),
          if (_viewMode == 0 && a.latin.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              a.latin,
              style: TextStyle(
                fontSize: prayerSettings.translationFontSize - 0.5,
                fontStyle: FontStyle.italic,
                height: 1.5,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.65),
              ),
            ),
          ],
          if (_viewMode == 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: SirajTheme.gold.withValues(alpha: 0.6),
                    width: 2.5,
                  ),
                ),
              ),
              child: Text(
                a.translation,
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: prayerSettings.translationFontSize,
                  height: 1.6,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.85),
                ),
              ),
            ),
            if (tafsirOpen) _tafsirCard(a.numberInSurah),
          ],
        ],
      ),
    );
  }

  Widget _tafsirCard(int ayahNumber) {
    final currentMap = _tafsirCache[_tafsirSource];
    final isArabicTafsir = _tafsirSource == TafsirSource.sadi;
    Widget content;
    if (_tafsirLoading && currentMap == null) {
      content = Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Text(l10n.t('tafsirLoading'), style: const TextStyle(fontSize: 14)),
        ],
      );
    } else if (_tafsirFailed && currentMap == null) {
      content = InkWell(
        onTap: () => _ensureTafsir(_tafsirSource),
        child: Text(
          l10n.t('tafsirFailed'),
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).colorScheme.error,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    } else {
      final text = currentMap?[ayahNumber] ?? '-';
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            text,
            textAlign: isArabicTafsir ? TextAlign.right : TextAlign.justify,
            textDirection:
                isArabicTafsir ? TextDirection.rtl : TextDirection.ltr,
            style: isArabicTafsir
                ? sirajArabicStyle(context, size: 20, height: 1.9)
                : TextStyle(
                    fontSize: prayerSettings.translationFontSize - 0.5,
                    height: 1.65,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.82),
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            _tafsirSource.attribution,
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.5),
            ),
          ),
        ],
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final src in TafsirSource.values)
                ChoiceChip(
                  label: Text(src.label, style: const TextStyle(fontSize: 11.5)),
                  selected: _tafsirSource == src,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => _switchTafsirSource(src),
                ),
            ],
          ),
          const SizedBox(height: 10),
          content,
        ],
      ),
    );
  }

  Widget _endNavigator() {
    final next = _nextSurah;
    final prev = _prevSurah;
    if (next == null && prev == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: sirajHeaderGradient(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Positioned.fill(child: IslamicPattern()),
            Column(
              children: [
                Text(
                  '${l10n.t('finishedSurah')} ${widget.surah.nameLatin}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                const GoldOrnament(width: 40),
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (prev != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _goTo(prev),
                          icon: const Icon(Icons.arrow_back, size: 16),
                          label: Text(
                            prev.nameLatin,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.5)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                    if (prev != null && next != null) const SizedBox(width: 10),
                    if (next != null)
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () => _goTo(next),
                          style: FilledButton.styleFrom(
                            backgroundColor: SirajTheme.gold,
                            foregroundColor: const Color(0xFF3A2E10),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  '${l10n.t('nextSurah')}: ${next.nameLatin}',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward, size: 17),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: SirajTheme.gold),
            const SizedBox(height: 14),
            Text(l10n.t('ayahLoadFailed'),
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 6),
            Text(
              l10n.t('checkConnection'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.t('retry'))),
          ],
        ),
      ),
    );
  }
}

/// Nomor ayat dalam bingkai rosette emas (ornamen mushaf dengan angka Arab-Timur).
class _AyahBadge extends StatelessWidget {
  const _AyahBadge({required this.number});
  final int number;

  static String _toArabicDigits(int n) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((c) => digits[int.parse(c)]).join();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: SirajTheme.gold.withValues(alpha: 0.14),
        border: Border.all(color: SirajTheme.gold, width: 1.4),
      ),
      alignment: Alignment.center,
      child: Text(
        _toArabicDigits(number),
        style: const TextStyle(
          fontFamily: 'Amiri',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: SirajTheme.gold,
          height: 1.2,
        ),
      ),
    );
  }
}

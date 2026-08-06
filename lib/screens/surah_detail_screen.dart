import 'package:flutter/material.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/surah.dart';
import '../services/bookmark_service.dart';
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

  /// Bila diisi, daftar langsung digulir ke ayat ini (dari pembatas buku).
  final int? initialAyah;

  /// Daftar lengkap surat untuk navigasi lanjut/sebelumnya tanpa kembali.
  final List<Surah>? allSurahs;

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  final QuranService _service = QuranService();
  final ItemScrollController _scrollCtrl = ItemScrollController();
  List<Ayah>? _ayahs;
  bool _loading = true;
  bool _fromCache = false;
  String? _error;

  /// 0 = Lengkap (latin+terjemah+tafsir), 1 = Mode Baca (Arab saja),
  /// 2 = Mushaf (halaman Arab menyatu tanpa kartu).
  int _viewMode = 0;

  // Tafsir per ayat (dimuat malas, sekali per surat).
  Map<int, String>? _tafsir;
  bool _tafsirLoading = false;
  bool _tafsirFailed = false;
  final Set<int> _tafsirOpen = {};

  /// Basmalah ditampilkan di awal semua surat kecuali Al-Fatihah (sudah
  /// menjadi ayat 1) dan At-Taubah (tanpa basmalah).
  bool get _showBismillah =>
      widget.surah.number != 1 && widget.surah.number != 9;

  @override
  void initState() {
    super.initState();
    _load();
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
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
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

  Future<void> _toggleBookmark(Ayah a) async {
    final saved = bookmarkService.isSaved(widget.surah.number, a.numberInSurah);
    if (saved) {
      await bookmarkService.clear();
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.t('bookmarkRemoved'))));
      }
    } else {
      await bookmarkService.save(
        surah: widget.surah.number,
        ayah: a.numberInSurah,
        name: widget.surah.nameLatin,
      );
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                '${l10n.t('bookmarkSavedPrefix')} ${widget.surah.nameLatin} ${l10n.t('verse')} ${a.numberInSurah}')));
      }
    }
  }

  // ------------------------------------------------------------------ tafsir
  Future<void> _toggleTafsir(int ayahNumber) async {
    if (_tafsirOpen.contains(ayahNumber)) {
      setState(() => _tafsirOpen.remove(ayahNumber));
      return;
    }
    setState(() => _tafsirOpen.add(ayahNumber));
    await _ensureTafsir();
  }

  Future<void> _ensureTafsir() async {
    if (_tafsir != null || _tafsirLoading) return;
    setState(() {
      _tafsirLoading = true;
      _tafsirFailed = false;
    });
    try {
      final res = await _service.getTafsir(widget.surah.number);
      if (mounted) setState(() => _tafsir = res.items);
    } catch (_) {
      if (mounted) setState(() => _tafsirFailed = true);
    } finally {
      if (mounted) setState(() => _tafsirLoading = false);
    }
  }

  // -------------------------------------------------------------- navigasi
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
    return Scaffold(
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
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                          itemCount: _ayahs!.length + offset + 1,
                          itemBuilder: (context, i) {
                            if (_showBismillah && i == 0) return _bismillah();
                            if (i == _ayahs!.length + offset) {
                              return _endNavigator();
                            }
                            return _ayahTile(_ayahs![i - offset]);
                          },
                        ),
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
                padding: const EdgeInsets.fromLTRB(8, 6, 16, 22),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Spacer(),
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
                          fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.surah.nameArabic,
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: SirajTheme.goldSoft,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 8),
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

  /// Saklar 3 mode: Lengkap -> Mode Baca -> Mushaf -> kembali ke Lengkap.
  /// Label tombol menunjukkan mode yang akan dituju.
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? SirajTheme.gold
              : Colors.white.withValues(alpha: 0.14),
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
              size: 16,
              color: active ? const Color(0xFF3A2E10) : Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: active ? const Color(0xFF3A2E10) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Placeholder shimmer berbentuk kartu ayat selama data dimuat.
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

  /// Tampilan mushaf: seluruh ayat menyatu seperti halaman Al-Qur'an cetak.
  Widget _mushafView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
      children: [
        if (_showBismillah) _bismillah(),
        RichText(
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
          text: TextSpan(
            style: sirajArabicStyle(context, size: 27, height: 2.3),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: saved
            ? SirajTheme.gold.withValues(alpha: 0.08)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: saved
              ? SirajTheme.gold.withValues(alpha: 0.8)
              : SirajTheme.gold.withValues(alpha: 0.22),
          width: saved ? 1.8 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Baris atas: label pembatas + aksi (tafsir & bookmark)
          Row(
            children: [
              if (saved)
                Container(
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
              const Spacer(),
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
                      color: tafsirOpen
                          ? Theme.of(context).colorScheme.primary
                          : SirajTheme.gold,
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
          const SizedBox(height: 6),
          // Arab + nomor ayat berornamen (gaya mushaf)
          RichText(
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            text: TextSpan(
              style: sirajArabicStyle(context,
                  size: _viewMode == 1 ? 30 : 26, height: 2.2),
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
                fontSize: 14,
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
            const SizedBox(height: 14),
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
                style: TextStyle(
                  fontSize: 14.5,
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
    Widget content;
    if (_tafsirLoading) {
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
          Text(l10n.t('tafsirLoading'),
              style: const TextStyle(fontSize: 14)),
        ],
      );
    } else if (_tafsirFailed) {
      content = InkWell(
        onTap: _ensureTafsir,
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
      final text = _tafsir?[ayahNumber] ?? '-';
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              height: 1.65,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.t('tafsirSource'),
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.45),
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
          Row(
            children: [
              Icon(Icons.auto_stories,
                  size: 15, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                l10n.t('tafsir').toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          content,
        ],
      ),
    );
  }

  /// Kartu di akhir surat: lanjut ke surat berikutnya tanpa kembali.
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
                                color:
                                    Colors.white.withValues(alpha: 0.5)),
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                    if (prev != null && next != null)
                      const SizedBox(width: 10),
                    if (next != null)
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () => _goTo(next),
                          style: FilledButton.styleFrom(
                            backgroundColor: SirajTheme.gold,
                            foregroundColor: const Color(0xFF3A2E10),
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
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

/// Nomor ayat dalam lingkaran emas (ornamen mushaf).
class _AyahBadge extends StatelessWidget {
  const _AyahBadge({required this.number});
  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: SirajTheme.gold.withValues(alpha: 0.12),
        border: Border.all(color: SirajTheme.gold, width: 1.4),
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: SirajTheme.gold,
        ),
      ),
    );
  }
}

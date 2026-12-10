import 'dart:async';
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../data/quran_meta.dart';
import '../l10n/app_strings.dart';
import '../models/surah.dart';
import '../services/app_database.dart';
import '../services/bookmark_service.dart';
import '../services/prayer_settings_controller.dart';
import '../services/quran_service.dart';
import '../widgets/app_header.dart';
import '../widgets/section_card.dart';
import '../widgets/skeleton.dart';
import 'surah_detail_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen>
    with SingleTickerProviderStateMixin {
  final QuranService _service = QuranService();
  late final TabController _tab;
  List<Surah> _all = [];
  List<Surah> _filtered = [];
  List<AyahSearchResult> _ayahMatches = [];
  bool _loading = true;
  bool _fromCache = false;
  String? _error;
  int _todayRead = 0;
  int _totalRead = 0;
  int _cachedSurahs = 0;
  final _searchCtrl = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    bookmarkService.addListener(_refresh);
    prayerSettings.addListener(_refresh);
    _load();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _tab.dispose();
    bookmarkService.removeListener(_refresh);
    prayerSettings.removeListener(_refresh);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      _loadStats();
      setState(() {});
    }
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _loadStats() async {
    try {
      final today = await AppDatabase.instance.getTodayAyahsRead(_todayKey());
      final total = await AppDatabase.instance.getTotalAyahsRead();
      final cached = await AppDatabase.instance.cachedSurahCount();
      if (mounted) {
        setState(() {
          _todayRead = today;
          _totalRead = total;
          _cachedSurahs = cached;
        });
      }
    } catch (_) {}
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _service.getSurahList();
      await _loadStats();
      if (mounted) {
        setState(() {
          _all = res.items;
          _filtered = res.items;
          _fromCache = res.fromCache;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _filter(String q) {
    final ql = q.trim().toLowerCase();
    setState(() {
      _filtered = _all.where((s) {
        return s.nameLatin.toLowerCase().contains(ql) ||
            s.englishTranslation.toLowerCase().contains(ql) ||
            s.number.toString() == q.trim();
      }).toList();
    });
    _searchDebounce?.cancel();
    if (ql.length < 3) {
      setState(() => _ayahMatches = []);
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 280), () async {
      final hits = await _service.searchAyahs(ql);
      if (mounted) setState(() => _ayahMatches = hits);
    });
  }

  void _openSurah(int surahNumber, {int? ayah}) {
    final match = _all.where((s) => s.number == surahNumber);
    if (match.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.t('surahListLoading'))),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SurahDetailScreen(
          surah: match.first,
          initialAyah: ayah,
          allSurahs: _all,
        ),
      ),
    ).then((_) => _loadStats());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppHeader(
          title: l10n.t('titleQuran'),
          subtitle: l10n.t('quranSubtitle'),
          icon: Icons.menu_book_outlined,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: _tilawahTracker(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.3)),
            ),
            child: TabBar(
              controller: _tab,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                gradient: sirajHeaderGradient(context),
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Theme.of(context).colorScheme.onSurface,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              tabs: [
                Tab(text: l10n.t('tabSurah')),
                Tab(text: l10n.t('tabJuz')),
                Tab(
                  text:
                      '${l10n.t('tabBookmarks')} (${bookmarkService.items.length})',
                ),
              ],
            ),
          ),
        ),
        if (_fromCache) _offlineChip(),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              _surahTab(),
              _juzTab(),
              _bookmarksTab(),
            ],
          ),
        ),
      ],
    );
  }

  /// Pelacak tilawah harian & khatam pribadi (tanpa fitur pamer/sosial).
  Widget _tilawahTracker() {
    final target = prayerSettings.dailyAyahTarget;
    final progress = (target == 0 ? 0.0 : _todayRead / target).clamp(0.0, 1.0);
    final khatamPct = ((_totalRead % totalQuranAyahs) / totalQuranAyahs * 100);
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.auto_stories_outlined, color: primary, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${l10n.t('dailyTilawah')}: $_todayRead / $target ${l10n.t('verse')}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Text(
                '${l10n.t('khatamLabel')} ${khatamPct.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: SirajTheme.gold,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation<Color>(
                progress >= 1 ? primary : SirajTheme.gold,
              ),
            ),
          ),
          if (_cachedSurahs > 0) ...[
            const SizedBox(height: 5),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '$_cachedSurahs / 114 ${l10n.t('surahOfflineReady')}',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _surahTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: _filter,
            decoration: InputDecoration(
              hintText: l10n.t('searchSurahOrAyah'),
              prefixIcon: Icon(Icons.search,
                  color: Theme.of(context).colorScheme.primary),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        _filter('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Theme.of(context).cardTheme.color,
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    BorderSide(color: SirajTheme.gold.withValues(alpha: 0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    BorderSide(color: SirajTheme.gold.withValues(alpha: 0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary, width: 1.5),
              ),
            ),
          ),
        ),
        if (bookmarkService.hasBookmark && _searchCtrl.text.isEmpty)
          _bookmarkResumeCard(),
        Expanded(
          child: _loading
              ? _skeletonList()
              : _error != null
                  ? _errorView()
                  : (_filtered.isEmpty && _ayahMatches.isEmpty)
                      ? Center(child: Text(l10n.t('noSurahFound')))
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            children: [
                              if (_ayahMatches.isNotEmpty) ...[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    '${l10n.t('ayahSearchHits')} (${_ayahMatches.length})',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                                for (final hit in _ayahMatches.take(10))
                                  _ayahSearchCard(hit),
                                const SizedBox(height: 8),
                              ],
                              for (final s in _filtered) _surahTile(s),
                            ],
                          ),
                        ),
        ),
      ],
    );
  }

  Widget _ayahSearchCard(AyahSearchResult hit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openSurah(hit.surahNumber, ayah: hit.ayahNumber),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    '${hit.surahName} : ${hit.ayahNumber}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right,
                      size: 18, color: SirajTheme.gold),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                hit.translation,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _juzTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      itemCount: quranJuzList.length,
      itemBuilder: (context, i) {
        final j = quranJuzList[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _openSurah(j.surahNumber, ayah: j.ayahNumber),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(18),
                border:
                    Border.all(color: SirajTheme.gold.withValues(alpha: 0.22)),
              ),
              child: Row(
                children: [
                  _DiamondNumber(number: j.number),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Juz ${j.number}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${j.surahName} • ${l10n.t('verse')} ${j.ayahNumber}',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    j.arabicStart,
                    textDirection: TextDirection.rtl,
                    style: sirajArabicStyle(context,
                            size: 20, height: 1.6, weight: FontWeight.w700)
                        .copyWith(color: sirajArabicAccent(context)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _bookmarksTab() {
    final items = bookmarkService.items;
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bookmark_border,
                  size: 48, color: SirajTheme.gold),
              const SizedBox(height: 12),
              Text(
                l10n.t('bookmarkEmpty'),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.t('bookmarkEmptyDesc'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final b = items[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _openSurah(b.surahNumber, ayah: b.ayahNumber),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(18),
                border:
                    Border.all(color: SirajTheme.gold.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: SirajTheme.gold.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.bookmark,
                        color: SirajTheme.gold, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.surahName,
                          style: const TextStyle(
                              fontSize: 15.5, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${l10n.t('verse')} ${b.ayahNumber}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: SirajTheme.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () =>
                        bookmarkService.remove(b.surahNumber, b.ayahNumber),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _bookmarkResumeCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          if (bookmarkService.surahNumber != null) {
            _openSurah(
              bookmarkService.surahNumber!,
              ayah: bookmarkService.ayahNumber,
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            gradient: sirajHeaderGradient(context),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.bookmark,
                    color: SirajTheme.goldSoft, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.t('bookmarkSection'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${bookmarkService.surahName} — ${l10n.t('verse')} ${bookmarkService.ayahNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: SirajTheme.gold,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.t('continueLabel'),
                  style: const TextStyle(
                    color: SirajTheme.kaaba,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _skeletonList() {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        for (var i = 0; i < 7; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                ShimmerBox(width: 46, height: 46, radius: 14),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(height: 15, radius: 7),
                      SizedBox(height: 8),
                      ShimmerBox(width: 140, height: 11, radius: 6),
                    ],
                  ),
                ),
                SizedBox(width: 14),
                ShimmerBox(width: 40, height: 26, radius: 8),
              ],
            ),
          ),
      ],
    );
  }

  Widget _offlineChip() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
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

  Widget _surahTile(Surah s) {
    final hasBookmarkHere = bookmarkService.hasSurahBookmark(s.number);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openSurah(s.number),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: hasBookmarkHere
                  ? SirajTheme.gold.withValues(alpha: 0.7)
                  : SirajTheme.gold.withValues(alpha: 0.2),
              width: hasBookmarkHere ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              _DiamondNumber(number: s.number),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Hero(
                            tag: 'surah_name_${s.number}',
                            child: Material(
                              type: MaterialType.transparency,
                              child: Text(
                                s.nameLatin,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w800),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                        if (hasBookmarkHere) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.bookmark,
                              color: SirajTheme.gold, size: 16),
                        ],
                      ],
                    ),
                    if (s.englishTranslation.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        s.englishTranslation,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontStyle: FontStyle.italic,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        TagChip(text: s.revelationLabel),
                        const SizedBox(width: 8),
                        Text(
                          '${s.numberOfAyahs} ${l10n.t('verse')}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                s.nameArabic,
                style: sirajArabicStyle(context,
                        size: 21, height: 1.6, weight: FontWeight.w700)
                    .copyWith(color: sirajArabicAccent(context)),
              ),
            ],
          ),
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
            Text(l10n.t('quranLoadFailed'),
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

class _DiamondNumber extends StatelessWidget {
  const _DiamondNumber({required this.number});
  final int number;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 46,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: 0.785398,
            child: Container(
              width: 33,
              height: 33,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: SirajTheme.gold.withValues(alpha: 0.7), width: 1.4),
              ),
            ),
          ),
          Text(
            '$number',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14.5,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/surah.dart';
import '../services/bookmark_service.dart';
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

class _QuranScreenState extends State<QuranScreen> {
  final QuranService _service = QuranService();
  List<Surah> _all = [];
  List<Surah> _filtered = [];
  bool _loading = true;
  bool _fromCache = false;
  String? _error;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    bookmarkService.addListener(_refresh);
    _load();
  }

  @override
  void dispose() {
    bookmarkService.removeListener(_refresh);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _service.getSurahList();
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
    setState(() {
      _filtered = _all.where((s) {
        final ql = q.toLowerCase();
        return s.nameLatin.toLowerCase().contains(ql) ||
            s.englishTranslation.toLowerCase().contains(ql) ||
            s.number.toString() == q;
      }).toList();
    });
  }

  void _openBookmark() {
    final num = bookmarkService.surahNumber;
    if (num == null) return;
    final match = _all.where((s) => s.number == num);
    if (match.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Daftar surat belum termuat. Coba lagi sesaat.')));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SurahDetailScreen(
          surah: match.first,
          initialAyah: bookmarkService.ayahNumber,
          allSurahs: _all,
        ),
      ),
    );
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
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: _filter,
            decoration: InputDecoration(
              hintText: l10n.t('searchSurah'),
              prefixIcon: Icon(Icons.search,
                  color: Theme.of(context).colorScheme.primary),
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
        if (_fromCache) _offlineChip(),
        if (bookmarkService.hasBookmark) _bookmarkResumeCard(),
        Expanded(
          child: _loading
              ? _skeletonList()
              : _error != null
                  ? _errorView()
                  : _filtered.isEmpty
                      ? Center(child: Text(l10n.t('noSurahFound')))
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: _filtered.length,
                            itemBuilder: (context, i) =>
                                _surahTile(_filtered[i]),
                          ),
                        ),
        ),
      ],
    );
  }

  Widget _bookmarkResumeCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _openBookmark,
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

  /// Placeholder shimmer berbentuk tile surah selama data dimuat.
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
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
    final hasBookmarkHere = bookmarkService.surahNumber == s.number;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => SurahDetailScreen(surah: s, allSurahs: _all)),
        ),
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
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800),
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
                          '${s.numberOfAyahs} Ayat',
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
            const Text('Gagal memuat Al-Qur\'an',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 6),
            Text(
              'Periksa koneksi internet Anda lalu coba lagi.',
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

/// Nomor surat dalam bingkai wajik (khas mushaf).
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
            angle: 0.785398, // 45°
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
              fontSize: 15,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

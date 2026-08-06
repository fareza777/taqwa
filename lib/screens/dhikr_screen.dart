import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_theme.dart';
import '../data/dhikr_data.dart';
import '../data/dua_data.dart';
import '../l10n/app_strings.dart';
import '../widgets/app_header.dart';

class DhikrScreen extends StatefulWidget {
  const DhikrScreen({super.key});

  @override
  State<DhikrScreen> createState() => _DhikrScreenState();
}

class _DhikrScreenState extends State<DhikrScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  // hitungan per item, key = id item
  final Map<int, int> _counts = {};

  @override
  void initState() {
    super.initState();
    // +1 untuk tab "Doa Harian" setelah kategori dzikir pagi & petang.
    _tab = TabController(length: dhikrData.length + 1, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppHeader(
          title: l10n.t('titleDhikr'),
          subtitle: l10n.t('dhikrSubtitle'),
          icon: Icons.auto_awesome_outlined,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              // Label pendek ("Pagi" / "Petang") agar tiga tab muat tanpa
              // terpotong; judul lengkap tetap tampil di dalam konten.
              tabs: [
                ...dhikrData.map(
                    (c) => Tab(text: c.title.replaceAll('Dzikir ', ''))),
                Tab(text: l10n.t('duaTab')),
              ],
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              ...dhikrData.map((c) => _categoryList(c)),
              _duaList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _categoryList(DhikrCategory cat) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Text(
            cat.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
        ),
        const SizedBox(height: 6),
        ...cat.items.map((d) => _dhikrCard(d)),
      ],
    );
  }

  // ------------------------------------------------------------- Doa harian
  Widget _duaList() {
    final categories = <String>[];
    for (final d in duaData) {
      if (!categories.contains(d.category)) categories.add(d.category);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Text(
            l10n.t('duaSubtitle'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
        ),
        const SizedBox(height: 6),
        for (final c in categories) ...[
          _duaSectionHeader(c),
          ...duaData.where((d) => d.category == c).map(_duaCard),
        ],
      ],
    );
  }

  Widget _duaSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: SirajTheme.gold,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _duaCard(DuaItem d) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: SirajTheme.gold.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  d.title,
                  style: const TextStyle(
                      fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  d.source,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: SirajTheme.gold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            d.arabic,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: sirajArabicStyle(context, size: 23, height: 2.0),
          ),
          const SizedBox(height: 12),
          Text(
            d.latin,
            style: TextStyle(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              height: 1.55,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            d.translation,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.6,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dhikrCard(DhikrItem d) {
    final current = _counts[d.id] ?? 0;
    final target = d.count;
    final done = current >= target;
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: done
            ? primary.withValues(alpha: 0.08)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: done
              ? primary.withValues(alpha: 0.5)
              : SirajTheme.gold.withValues(alpha: 0.22),
          width: done ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  d.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: done ? primary : null,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: SirajTheme.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  d.source,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: SirajTheme.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            d.arabic,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: sirajArabicStyle(context, size: 24, height: 1.9),
          ),
          const SizedBox(height: 12),
          Text(
            d.transliteration,
            style: TextStyle(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              height: 1.5,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            d.translation,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: target == 0 ? 0 : current / target,
              minHeight: 6,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.10),
              valueColor: AlwaysStoppedAnimation<Color>(
                  done ? primary : SirajTheme.gold),
            ),
          ),
          const SizedBox(height: 12),
          _counter(d, current, target, done),
        ],
      ),
    );
  }

  Widget _counter(DhikrItem d, int current, int target, bool done) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => setState(() => _counts[d.id] = 0),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: SirajTheme.gold.withValues(alpha: 0.4)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restart_alt, size: 16, color: SirajTheme.gold),
                  SizedBox(width: 6),
                  Text('Reset',
                      style: TextStyle(
                          color: SirajTheme.gold,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: InkWell(
            onTap: () {
              final next = (current + 1).clamp(0, target);
              // Haptik: getar lembut tiap hitungan, getar tegas saat tuntas.
              if (next == target && current < target) {
                HapticFeedback.mediumImpact();
              } else if (next > current) {
                HapticFeedback.selectionClick();
              }
              setState(() => _counts[d.id] = next);
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: done ? sirajHeaderGradient(context) : null,
                color: done ? null : SirajTheme.gold,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(done ? Icons.check_circle : Icons.touch_app,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    done
                        ? 'Selesai, Alhamdulillah'
                        : 'Hitung  $current / $target',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

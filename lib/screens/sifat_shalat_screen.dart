import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../data/sifat_shalat_data.dart';
import '../l10n/app_strings.dart';
import '../widgets/islamic_pattern.dart';

/// Panduan Sifat Shalat Nabi ﷺ: gerakan (ilustrasi siluet polos tanpa wajah)
/// dan bacaan sahih sesuai kitab Syaikh Muhammad Nashiruddin al-Albani.
class SifatShalatScreen extends StatelessWidget {
  const SifatShalatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _header(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  for (var i = 0; i < sifatShalatSteps.length; i++)
                    _stepCard(context, i, sifatShalatSteps[i]),
                  _sourceNote(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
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
                padding: const EdgeInsets.fromLTRB(8, 6, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Spacer(),
                        const Icon(Icons.self_improvement,
                            color: SirajTheme.goldSoft),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        l10n.t('sifatTitle'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        l10n.t('sifatSubtitle'),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: GoldOrnament(width: 40),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepCard(BuildContext context, int index, PrayerStep step) {
    final primary = Theme.of(context).colorScheme.primary;
    final rulingColor = switch (step.ruling) {
      'Rukun' => primary,
      'Wajib' => const Color(0xFFB76E00),
      _ => SirajTheme.gold,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [SirajTheme.goldSoft, SirajTheme.gold],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: SirajTheme.gold.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Color(0xFF3A2E10),
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  step.title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: rulingColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  step.ruling.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: rulingColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withValues(alpha: 0.07),
                  border: Border.all(
                    color: SirajTheme.gold.withValues(alpha: 0.35),
                  ),
                ),
                padding: const EdgeInsets.all(8),
                child: Image.asset('assets/figures/${step.image}'),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.description,
                      textAlign: TextAlign.justify,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.6,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.78),
                      ),
                    ),
                    if (step.dalil != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Dalil: ${step.dalil}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: SirajTheme.gold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (step.recitations.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final r in step.recitations) _recitationBlock(context, r),
          ],
        ],
      ),
    );
  }

  Widget _recitationBlock(BuildContext context, PrayerStepRecitation r) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SirajTheme.gold.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: SirajTheme.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${l10n.t('sifatRecitation')} • ${r.label}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: SirajTheme.gold,
                  ),
                ),
              ),
              if (r.source != null)
                Text(
                  r.source!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: SirajTheme.gold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            r.arabic,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: sirajArabicStyle(context, size: 22, height: 2.0),
          ),
          if (r.latin != null) ...[
            const SizedBox(height: 10),
            Text(
              r.latin!,
              style: TextStyle(
                fontSize: 13.5,
                fontStyle: FontStyle.italic,
                height: 1.5,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.65),
              ),
            ),
          ],
          if (r.meaning != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: SirajTheme.gold.withValues(alpha: 0.6),
                    width: 2.5,
                  ),
                ),
              ),
              child: Text(
                r.meaning!,
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.82),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _sourceNote(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_outlined,
              size: 16,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.45)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.t('sifatSource'),
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.5,
                fontStyle: FontStyle.italic,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.45),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

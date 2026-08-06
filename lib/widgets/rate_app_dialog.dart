import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';

/// Menampilkan dialog penilaian bintang yang premium.
/// Bintang 4-5 diarahkan ke halaman Play Store; di bawah itu cukup
/// ucapan terima kasih atas masukannya.
Future<void> showRateAppDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (_) => const _RateAppDialog(),
  );
}

class _RateAppDialog extends StatefulWidget {
  const _RateAppDialog();

  @override
  State<_RateAppDialog> createState() => _RateAppDialogState();
}

class _RateAppDialogState extends State<_RateAppDialog> {
  int _stars = 5;
  bool _busy = false;

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final high = _stars >= 4;
    if (high) {
      try {
        await InAppReview.instance.openStoreListing();
      } catch (_) {
        // Play Store belum tersedia (mis. aplikasi belum rilis) — abaikan.
      }
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.t(high ? 'rateThanks' : 'rateLowThanks')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SirajTheme.gold.withValues(alpha: 0.14),
              ),
              child: const Icon(Icons.star_rounded,
                  color: SirajTheme.gold, size: 34),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.t('rateDialogTitle'),
              style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.t('rateDialogDesc'),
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
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  GestureDetector(
                    onTap: () => setState(() => _stars = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          i <= _stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          key: ValueKey(i <= _stars),
                          size: 40,
                          color: i <= _stars
                              ? SirajTheme.gold
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.t('rateLater')),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: SirajTheme.gold,
                    foregroundColor: const Color(0xFF3A2E10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 26, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.2, color: Color(0xFF3A2E10)),
                        )
                      : Text(
                          l10n.t('rateSubmit'),
                          style:
                              const TextStyle(fontWeight: FontWeight.w800),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../app_theme.dart';
import 'islamic_pattern.dart';

/// Header gradien emerald dengan pola geometri Islam yang halus.
/// Tinggi fleksibel mengikuti isi, sehingga tidak pernah overflow.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.minHeight = 148,
    this.gradient,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final double minHeight;

  /// Gradien kustom (mis. gradien langit mengikuti waktu). Bila null,
  /// memakai gradien tema standar.
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        gradient: gradient ?? sirajHeaderGradient(context),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: SirajTheme.emeraldDark.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: Stack(
          children: [
            const Positioned.fill(child: IslamicPattern()),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child:
                            Icon(icon, color: SirajTheme.goldSoft, size: 28),
                      ),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14.5,
                          height: 1.45,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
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
}

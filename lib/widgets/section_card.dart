import 'package:flutter/material.dart';
import '../app_theme.dart';

/// Kartu dengan tepi emas tipis dan sudut membulat, dipakai berulang di app.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Card(child: Padding(padding: padding, child: child));
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Card(child: Padding(padding: padding, child: child)),
    );
  }
}

/// Label kecil bergaya "chip" emas.
class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: SirajTheme.gold.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: SirajTheme.gold,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

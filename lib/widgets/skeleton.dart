import 'package:flutter/material.dart';

/// Kotak placeholder dengan efek shimmer yang bergerak halus —
/// pengganti spinner agar loading terasa cepat dan premium.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = 12,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final base = onSurface.withValues(alpha: 0.07);
    final highlight = onSurface.withValues(alpha: 0.16);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        // Pita highlight menyapu dari kiri ke kanan.
        final beginX = -1.5 + 3 * _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(beginX, 0),
              end: Alignment(beginX + 1.0, 0),
              colors: [base, highlight, base],
            ),
          ),
        );
      },
    );
  }
}

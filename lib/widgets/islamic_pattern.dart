import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Hiasan pola geometri Islam (bintang segi delapan) yang tipis dan elegan.
/// Dipakai sebagai overlay pada header & kartu gradien.
class IslamicPattern extends StatelessWidget {
  const IslamicPattern({super.key, this.color, this.tileSize = 46});

  final Color? color;
  final double tileSize;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _IslamicPatternPainter(
        color ?? Colors.white.withValues(alpha: 0.07),
        tileSize,
      ),
    );
  }
}

class _IslamicPatternPainter extends CustomPainter {
  _IslamicPatternPainter(this.color, this.tileSize);

  final Color color;
  final double tileSize;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final half = tileSize / 2;
    final cols = (size.width / tileSize).ceil() + 1;
    final rows = (size.height / tileSize).ceil() + 1;
    for (var r = -1; r <= rows; r++) {
      for (var c = -1; c <= cols; c++) {
        final center = Offset(c * tileSize + half, r * tileSize + half);
        _star(canvas, paint, center, tileSize * 0.36);
      }
    }
  }

  /// Bintang segi-8 = dua bujur sangkar yang diputar 45°.
  void _star(Canvas canvas, Paint paint, Offset center, double radius) {
    for (final rot in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = rot + math.pi / 4 + i * math.pi / 2;
        final p = center + Offset(math.cos(a), math.sin(a)) * radius * 1.35;
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _IslamicPatternPainter old) =>
      old.color != color || old.tileSize != tileSize;
}

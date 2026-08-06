import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_theme.dart';

/// Kompas Kiblat premium: dial berukir derajat, huruf mata angin,
/// penanda Ka'bah pada sudut kiblat, dan jarum tetap di atas.
class QiblaCompass extends StatelessWidget {
  const QiblaCompass({
    super.key,
    required this.heading,
    required this.qiblaBearing,
  });

  /// Arah hadap ponsel (derajat dari utara sejati).
  final double heading;

  /// Arah kiblat (derajat dari utara sejati).
  final double qiblaBearing;

  double get _relative => ((qiblaBearing - heading) % 360 + 360) % 360;
  bool get aligned => _relative < 5 || _relative > 355;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 320,
      height: 320,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Dial berputar mengikuti heading ponsel
          Transform.rotate(
            angle: -heading * math.pi / 180,
            child: CustomPaint(
              size: const Size(300, 300),
              painter: CompassDialPainter(
                qiblaAngle: qiblaBearing,
                aligned: aligned,
                faceColor: isDark ? SirajTheme.nightCard : Colors.white,
                onFace: scheme.onSurface,
                primary: scheme.primary,
              ),
            ),
          ),
          // Jarum tetap menunjuk arah pandang ponsel
          Positioned(
            top: 0,
            child: Icon(
              Icons.arrow_drop_down,
              size: 36,
              color: aligned ? scheme.primary : SirajTheme.gold,
            ),
          ),
          // Angka di tengah
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (aligned) ...[
                Icon(Icons.check_circle, color: scheme.primary, size: 24),
                const SizedBox(height: 2),
              ],
              Text(
                '${qiblaBearing.toStringAsFixed(1)}°',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: aligned ? scheme.primary : scheme.onSurface,
                ),
              ),
              Text(
                aligned ? 'SELARAS KIBLAT' : 'DARI UTARA',
                style: TextStyle(
                  fontSize: 12.5,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                  color: aligned
                      ? scheme.primary
                      : scheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Menggambar dial kompas: garis derajat, huruf mata angin, busur emas,
/// dan penanda Ka'bah pada sudut kiblat.
class CompassDialPainter extends CustomPainter {
  CompassDialPainter({
    required this.qiblaAngle,
    required this.aligned,
    required this.faceColor,
    required this.onFace,
    required this.primary,
  });

  final double qiblaAngle;
  final bool aligned;
  final Color faceColor;
  final Color onFace;
  final Color primary;

  static double _rad(double deg) => deg * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;

    // Wajah dial
    canvas.drawCircle(center, r - 2, Paint()..color = faceColor);
    canvas.drawCircle(
      center,
      r - 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = SirajTheme.gold.withValues(alpha: 0.55),
    );
    canvas.drawCircle(
      center,
      r - 24,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = onFace.withValues(alpha: 0.10),
    );

    // Garis-garis derajat
    final tick = Paint()..strokeCap = StrokeCap.round;
    for (var d = 0; d < 360; d += 5) {
      final major = d % 90 == 0;
      final med = d % 30 == 0;
      final len = major ? 16.0 : med ? 11.0 : 6.0;
      tick
        ..strokeWidth = major ? 2.2 : med ? 1.5 : 1.0
        ..color = major
            ? onFace.withValues(alpha: 0.70)
            : med
                ? onFace.withValues(alpha: 0.40)
                : onFace.withValues(alpha: 0.20);
      final a = _rad(d.toDouble());
      final dir = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
          center + dir * (r - 6), center + dir * (r - 6 - len), tick);
    }

    // Huruf mata angin
    const labels = {'N': 0, 'E': 90, 'S': 180, 'W': 270};
    labels.forEach((t, deg) {
      final a = _rad(deg.toDouble());
      final dir = Offset(math.sin(a), -math.cos(a));
      final tp = TextPainter(
        text: TextSpan(
          text: t,
          style: TextStyle(
            fontSize: t == 'N' ? 20 : 15,
            fontWeight: FontWeight.w800,
            color: t == 'N' ? primary : onFace.withValues(alpha: 0.65),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final p = center + dir * (r - 42) - Offset(tp.width / 2, tp.height / 2);
      tp.paint(canvas, p);
    });

    // Busur emas di sekitar sudut kiblat
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r - 30),
      _rad(qiblaAngle - 90 - 7),
      _rad(14),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = SirajTheme.gold,
    );

    // Penanda Ka'bah pada sudut kiblat
    final qa = _rad(qiblaAngle);
    final qdir = Offset(math.sin(qa), -math.cos(qa));
    final kp = center + qdir * (r - 60);
    canvas.save();
    canvas.translate(kp.dx, kp.dy);
    canvas.rotate(qa);
    if (aligned) {
      canvas.drawCircle(
          Offset.zero, 24, Paint()..color = SirajTheme.gold.withValues(alpha: 0.30));
    }
    final kaaba = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-15, -15, 30, 30), const Radius.circular(6));
    canvas.drawRRect(kaaba, Paint()..color = const Color(0xFF161616));
    canvas.drawRRect(
      kaaba,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = SirajTheme.gold,
    );
    // Kiswah: pita emas pada Ka'bah
    canvas.drawRect(
        const Rect.fromLTWH(-15, -6, 30, 4), Paint()..color = SirajTheme.gold);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CompassDialPainter old) =>
      old.qiblaAngle != qiblaAngle ||
      old.aligned != aligned ||
      old.faceColor != faceColor ||
      old.onFace != onFace;
}

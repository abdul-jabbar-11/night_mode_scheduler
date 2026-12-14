import 'package:flutter/material.dart';

/// Small decorative moon with stars for the add / edit screen.
class MoonArt extends StatelessWidget {
  const MoonArt({super.key, this.height = 140});

  final double height;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: const CustomPaint(painter: _MoonPainter()),
      ),
    );
  }
}

class _MoonPainter extends CustomPainter {
  const _MoonPainter();

  // dx, dy (fraction of size) and radius in px.
  static const _stars = [
    (0.18, 0.25, 1.8),
    (0.30, 0.70, 1.2),
    (0.38, 0.18, 1.4),
    (0.66, 0.22, 1.6),
    (0.78, 0.62, 1.2),
    (0.86, 0.30, 1.8),
    (0.12, 0.60, 1.4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.height * 0.34;

    // Soft lime glow behind the moon.
    final glowRect = Rect.fromCircle(center: center, radius: r * 1.9);
    canvas.drawCircle(
      center,
      r * 1.9,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x33B9FF38), Color(0x00B9FF38)],
        ).createShader(glowRect),
    );

    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: r)),
      Path()
        ..addOval(Rect.fromCircle(
          center: center.translate(r * 0.55, -r * 0.25),
          radius: r * 0.85,
        )),
    );
    canvas.drawPath(moon, Paint()..color = const Color(0xFFB7C0DA));

    final starPaint = Paint()..color = Colors.white;
    for (final (dx, dy, radius) in _stars) {
      canvas.drawCircle(
          Offset(size.width * dx, size.height * dy), radius, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

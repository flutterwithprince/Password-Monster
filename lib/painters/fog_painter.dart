import 'dart:math';
import 'package:flutter/material.dart';

class FogPainter extends CustomPainter {
  final double time;
  final Color fogColor;
  final double intensity;

  const FogPainter({
    required this.time,
    required this.fogColor,
    this.intensity = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawFogLayer(canvas, size, time, 0.18 * intensity, 0.72);
    _drawFogLayer(canvas, size, time * 0.7 + 1.2, 0.12 * intensity, 0.55);
    _drawFogLayer(canvas, size, time * 1.3 + 2.5, 0.08 * intensity, 0.38);
    _drawSmokeRisers(canvas, size, time);
  }

  void _drawFogLayer(Canvas canvas, Size size, double t, double opacity, double heightFrac) {
    final h = size.height * heightFrac;
    final path = Path();

    path.moveTo(0, size.height);

    final segments = 8;
    final segW = size.width / segments;

    for (int i = 0; i <= segments; i++) {
      final x = i * segW;
      final waveY = sin(x / size.width * pi * 2.5 + t) * 28 +
          sin(x / size.width * pi * 5.0 + t * 1.4) * 14 +
          sin(x / size.width * pi * 1.2 + t * 0.6) * 20;
      path.lineTo(x, h + waveY);
    }

    path.lineTo(size.width, size.height);
    path.close();

    final fogPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fogColor.withAlpha((opacity * 255).round()),
          fogColor.withAlpha(((opacity + 0.15) * 255).round()),
        ],
      ).createShader(Rect.fromLTWH(0, h - 40, size.width, size.height - h + 40));

    canvas.drawPath(path, fogPaint);
  }

  void _drawSmokeRisers(Canvas canvas, Size size, double t) {
    for (int i = 0; i < 5; i++) {
      final baseX = size.width * (0.1 + i * 0.2) + sin(t * 0.4 + i) * 20;
      final riseAmount = (sin(t * 0.8 + i * 1.3) + 1) / 2;
      final smokeH = 60 + riseAmount * 80;
      final baseY = size.height * 0.65;

      final smokePath = Path();
      final steps = 10;
      for (int s = 0; s <= steps; s++) {
        final progress = s / steps;
        final x = baseX + sin(t * 0.6 + progress * pi + i) * 15 * progress;
        final y = baseY - smokeH * progress;
        final halfW = (10 + progress * 25) * (1 - progress * 0.3);

        if (s == 0) {
          smokePath.moveTo(x - halfW, y);
        } else {
          smokePath.lineTo(x - halfW, y);
        }
      }
      for (int s = steps; s >= 0; s--) {
        final progress = s / steps;
        final x = baseX + sin(t * 0.6 + progress * pi + i) * 15 * progress;
        final y = baseY - smokeH * progress;
        final halfW = (10 + progress * 25) * (1 - progress * 0.3);
        smokePath.lineTo(x + halfW, y);
      }
      smokePath.close();

      canvas.drawPath(
        smokePath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              fogColor.withAlpha((0.12 * intensity * 255).round()),
              Colors.transparent,
            ],
          ).createShader(Rect.fromLTWH(baseX - 40, baseY - smokeH, 80, smokeH)),
      );
    }
  }

  @override
  bool shouldRepaint(FogPainter old) => old.time != time || old.intensity != intensity;
}

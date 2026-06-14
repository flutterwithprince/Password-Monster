import 'dart:math';
import 'package:flutter/material.dart';

class CrystalPainter extends CustomPainter {
  final double fillLevel;
  final Color crystalColor;
  final Color glowColor;
  final double time;

  const CrystalPainter({
    required this.fillLevel,
    required this.crystalColor,
    required this.glowColor,
    required this.time,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final w = size.width;
    final h = size.height;

    _drawCrystalBase(canvas, cx, cy, w, h);
    _drawCrystalFill(canvas, cx, cy, w, h);
    _drawCrystalFacets(canvas, cx, cy, w, h);
    _drawCrystalGlow(canvas, cx, cy, w, h);
    _drawRuneMarks(canvas, cx, cy, w, h);
  }

  Path _buildCrystalPath(double cx, double cy, double w, double h) {
    final path = Path()
      ..moveTo(cx, cy - h * 0.5)
      ..lineTo(cx + w * 0.32, cy - h * 0.22)
      ..lineTo(cx + w * 0.42, cy + h * 0.18)
      ..lineTo(cx + w * 0.18, cy + h * 0.5)
      ..lineTo(cx - w * 0.18, cy + h * 0.5)
      ..lineTo(cx - w * 0.42, cy + h * 0.18)
      ..lineTo(cx - w * 0.32, cy - h * 0.22)
      ..close();
    return path;
  }

  void _drawCrystalBase(Canvas canvas, double cx, double cy, double w, double h) {
    final crystal = _buildCrystalPath(cx, cy, w, h);

    // Dark base
    canvas.drawPath(
      crystal,
      Paint()
        ..color = const Color(0xFF0A0A12)
        ..style = PaintingStyle.fill,
    );

    // Outer shell
    canvas.drawPath(
      crystal,
      Paint()
        ..color = crystalColor.withAlpha(50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawCrystalFill(Canvas canvas, double cx, double cy, double w, double h) {
    if (fillLevel <= 0) return;

    final pulse = sin(time * 2) * 0.025 + 1.0;
    final adjustedFill = fillLevel * pulse;

    // The fill region — clip to crystal shape then draw from bottom
    final crystal = _buildCrystalPath(cx, cy, w, h);
    canvas.save();
    canvas.clipPath(crystal);

    final topY = cy + h * 0.5 - h * adjustedFill;

    // Liquid fill with energy wave on top
    final fillPath = Path()
      ..moveTo(cx - w, topY + sin(time * 3) * 4)
      ..cubicTo(
        cx - w * 0.5, topY + sin(time * 3 + 1) * 4,
        cx + w * 0.5, topY + sin(time * 3 + 2) * 4,
        cx + w, topY + sin(time * 3 + 3) * 4,
      )
      ..lineTo(cx + w, cy + h)
      ..lineTo(cx - w, cy + h)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            crystalColor.withAlpha(100),
            crystalColor.withAlpha(180),
          ],
        ).createShader(Rect.fromLTWH(0, topY, w, cy + h * 0.5 - topY)),
    );

    // Shimmer line at the fill surface
    final shimmerPaint = Paint()
      ..color = glowColor.withAlpha(180)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final shimmerPath = Path()
      ..moveTo(cx - w, topY + sin(time * 3) * 4)
      ..cubicTo(
        cx - w * 0.5, topY + sin(time * 3 + 1) * 4,
        cx + w * 0.5, topY + sin(time * 3 + 2) * 4,
        cx + w, topY + sin(time * 3 + 3) * 4,
      );
    canvas.drawPath(shimmerPath, shimmerPaint);

    canvas.restore();
  }

  void _drawCrystalFacets(Canvas canvas, double cx, double cy, double w, double h) {
    final alpha = (fillLevel * 180).round().clamp(0, 255);

    // Center vertical split
    final centerLine = Path()
      ..moveTo(cx, cy - h * 0.5)
      ..lineTo(cx, cy + h * 0.5);
    canvas.drawPath(centerLine, Paint()..color = Color.fromARGB(alpha ~/ 3, crystalColor.r.toInt(), crystalColor.g.toInt(), crystalColor.b.toInt())..strokeWidth = 0.8..style = PaintingStyle.stroke);

    // Left facet
    final leftFacet = Path()
      ..moveTo(cx, cy - h * 0.5)
      ..lineTo(cx - w * 0.42, cy + h * 0.18)
      ..lineTo(cx, cy + h * 0.5);
    canvas.drawPath(
      leftFacet,
      Paint()
        ..color = Colors.white.withAlpha(alpha ~/ 6)
        ..style = PaintingStyle.fill,
    );

    // Right facet highlight
    final rightFacet = Path()
      ..moveTo(cx, cy - h * 0.5)
      ..lineTo(cx + w * 0.32, cy - h * 0.22)
      ..lineTo(cx + w * 0.42, cy + h * 0.18)
      ..lineTo(cx, cy + h * 0.5);
    canvas.drawPath(
      rightFacet,
      Paint()
        ..color = Colors.white.withAlpha(alpha ~/ 10)
        ..style = PaintingStyle.fill,
    );

    // Specular highlight near top
    final highlight = Rect.fromCenter(
      center: Offset(cx - w * 0.08, cy - h * 0.28),
      width: w * 0.12,
      height: h * 0.14,
    );
    canvas.drawOval(
      highlight,
      Paint()
        ..color = Colors.white.withAlpha(alpha ~/ 4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  void _drawCrystalGlow(Canvas canvas, double cx, double cy, double w, double h) {
    if (fillLevel <= 0.05) return;

    final glowIntensity = fillLevel;
    final pulse = (sin(time * 2.5) + 1) / 2;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + h * 0.05), width: w * 1.4, height: h * 1.2),
      Paint()
        ..color = glowColor.withAlpha(((0.06 + pulse * 0.04) * glowIntensity * 255).round())
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );
  }

  void _drawRuneMarks(Canvas canvas, double cx, double cy, double w, double h) {
    if (fillLevel < 0.25) return;

    final runeOpacity = ((fillLevel - 0.25) / 0.75).clamp(0.0, 1.0);
    final paint = Paint()
      ..color = glowColor.withAlpha((runeOpacity * 120).round())
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    // Simple rune marks at thirds
    for (int i = 1; i <= 3; i++) {
      final y = cy - h * 0.5 + h * i / 4;
      final rw = w * (0.15 + i * 0.04);
      canvas.drawLine(Offset(cx - rw, y), Offset(cx + rw, y), paint);
    }
  }

  @override
  bool shouldRepaint(CrystalPainter old) =>
      old.fillLevel != fillLevel || old.time != time || old.crystalColor != crystalColor;
}

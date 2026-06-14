import 'dart:math';
import 'package:flutter/material.dart';

class MonsterPainter extends CustomPainter {
  final double strength;
  final double breathValue;
  final double blinkValue;
  final double time;
  final bool isLegendary;

  const MonsterPainter({
    required this.strength,
    required this.breathValue,
    required this.blinkValue,
    required this.time,
    this.isLegendary = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (strength <= 0.0) {
      _drawEmptyCreature(canvas, size);
      return;
    }

    final center = Offset(size.width / 2, size.height / 2 + 10);
    final breathScale = 1.0 + sin(breathValue * pi * 2) * 0.022;
    final floatY = sin(breathValue * pi * 2) * 6.0;
    final bodyCenter = Offset(center.dx, center.dy + floatY);

    if (strength > 0.5) {
      _drawWings(canvas, size, bodyCenter, breathScale);
    }

    _drawBodyGlow(canvas, bodyCenter, breathScale);
    _drawBody(canvas, bodyCenter, breathScale);

    if (strength > 0.25) {
      _drawHorns(canvas, bodyCenter, breathScale);
    }
    if (strength > 0.5) {
      _drawArmor(canvas, bodyCenter, breathScale);
    }

    _drawEyes(canvas, bodyCenter, breathScale);

    if (strength > 0.75) {
      _drawEnergyAura(canvas, bodyCenter, breathScale);
      _drawLightning(canvas, size, bodyCenter);
    }

    if (isLegendary) {
      _drawLegendaryEffects(canvas, size, bodyCenter, breathScale);
    }
  }

  Color get _strengthColor {
    if (strength < 0.25) return const Color(0xFF8B0000);
    if (strength < 0.5) return const Color(0xFFD97706);
    if (strength < 0.75) return const Color(0xFF16A34A);
    return const Color(0xFF00E676);
  }

  Color get _strengthGlow {
    if (strength < 0.25) return const Color(0xFFFF2222);
    if (strength < 0.5) return const Color(0xFFFFAA00);
    if (strength < 0.75) return const Color(0xFF00FF66);
    return const Color(0xFF00FFCC);
  }

  double get _bodyWidth => lerpDouble(38, 140, strength);
  double get _bodyHeight => lerpDouble(55, 195, strength);

  double lerpDouble(double a, double b, double t) => a + (b - a) * t;

  void _drawGlow(Canvas canvas, Offset center, double radius, Color color, {double blur = 30}) {
    final paint = Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    canvas.drawCircle(center, radius, paint);
  }

  void _drawEmptyCreature(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 10);
    final floatY = sin(breathValue * pi * 2) * 4.0;
    final c = Offset(center.dx, center.dy + floatY);
    final breathScale = 1.0 + sin(breathValue * pi * 2) * 0.015;

    // Faint ambient glow
    _drawGlow(canvas, c, 35 * breathScale, const Color(0x228B0000), blur: 20);

    // Tiny body
    final bodyPath = _buildBlobPath(c, 30 * breathScale, 42 * breathScale);
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFF1A0000), const Color(0xFF080808)],
        stops: const [0.4, 1.0],
      ).createShader(Rect.fromCenter(center: c, width: 80, height: 80));
    canvas.drawPath(bodyPath, bodyPaint);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = const Color(0xFF330000).withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Scared tiny eyes
    _drawEyePair(canvas, c, 9 * breathScale, 14 * breathScale, const Color(0xFFFF1111), blinkValue, squeeze: 0.5);

    // Tiny trembling tendrils
    _drawTendrils(canvas, c, 30 * breathScale, 3, const Color(0x558B0000));
  }

  void _drawBodyGlow(Canvas canvas, Offset center, double breathScale) {
    final glowRadius = _bodyWidth * breathScale * 1.8;
    _drawGlow(canvas, center, glowRadius, _strengthColor.withValues(alpha: 0.12 + strength * 0.1), blur: 40);
    _drawGlow(canvas, center, glowRadius * 0.7, _strengthColor.withValues(alpha: 0.08), blur: 20);
  }

  void _drawBody(Canvas canvas, Offset center, double breathScale) {
    final w = _bodyWidth * breathScale;
    final h = _bodyHeight * breathScale;

    final bodyPath = strength > 0.5
        ? _buildAngularBodyPath(center, w, h, strength)
        : _buildBlobPath(center, w, h);

    final innerColor = Color.lerp(
      const Color(0xFF1A0000),
      const Color(0xFF0A0A14),
      (strength - 0.25).clamp(0.0, 1.0),
    )!;

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.3),
        colors: [
          innerColor,
          const Color(0xFF050505),
        ],
        stops: const [0.35, 1.0],
      ).createShader(Rect.fromCenter(center: center, width: w * 2.2, height: h * 2.2));
    canvas.drawPath(bodyPath, bodyPaint);

    // Subtle texture shading
    final shadePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.04),
          Colors.transparent,
          Colors.black.withValues(alpha: 0.5),
        ],
        stops: const [0.0, 0.4, 1.0],
      ).createShader(Rect.fromCenter(center: center, width: w * 2, height: h * 2));
    canvas.drawPath(bodyPath, shadePaint);

    // Rim light / outline
    final rimColor = _strengthColor.withValues(alpha: 0.25 + strength * 0.15);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 3),
    );
  }

  Path _buildBlobPath(Offset center, double w, double h) {
    final path = Path();
    final cp = [
      Offset(center.dx - w * 0.5, center.dy - h * 0.35),
      Offset(center.dx, center.dy - h * 0.62),
      Offset(center.dx + w * 0.5, center.dy - h * 0.35),
      Offset(center.dx + w * 0.55, center.dy + h * 0.15),
      Offset(center.dx + w * 0.3, center.dy + h * 0.52),
      Offset(center.dx, center.dy + h * 0.6),
      Offset(center.dx - w * 0.3, center.dy + h * 0.52),
      Offset(center.dx - w * 0.55, center.dy + h * 0.15),
    ];

    path.moveTo(cp[0].dx, cp[0].dy);
    for (int i = 0; i < cp.length; i++) {
      final next = cp[(i + 1) % cp.length];
      final ctrl = Offset((cp[i].dx + next.dx) / 2, (cp[i].dy + next.dy) / 2);
      path.quadraticBezierTo(cp[i].dx, cp[i].dy, ctrl.dx, ctrl.dy);
    }
    path.close();
    return path;
  }

  Path _buildAngularBodyPath(Offset center, double w, double h, double s) {
    final angularity = ((s - 0.5) / 0.5).clamp(0.0, 1.0);
    final path = Path();

    // Shoulder bumps and angular silhouette
    final pts = [
      Offset(center.dx - w * 0.35, center.dy - h * 0.52),
      Offset(center.dx - w * 0.55, center.dy - h * 0.25),
      Offset(center.dx - w * 0.7 - angularity * 15, center.dy - h * 0.05),
      Offset(center.dx - w * 0.6, center.dy + h * 0.2),
      Offset(center.dx - w * 0.35, center.dy + h * 0.5),
      Offset(center.dx, center.dy + h * 0.62),
      Offset(center.dx + w * 0.35, center.dy + h * 0.5),
      Offset(center.dx + w * 0.6, center.dy + h * 0.2),
      Offset(center.dx + w * 0.7 + angularity * 15, center.dy - h * 0.05),
      Offset(center.dx + w * 0.55, center.dy - h * 0.25),
      Offset(center.dx + w * 0.35, center.dy - h * 0.52),
      Offset(center.dx, center.dy - h * 0.65),
    ];

    path.moveTo(pts[0].dx, pts[0].dy);
    for (int i = 0; i < pts.length; i++) {
      final next = pts[(i + 1) % pts.length];
      final t = angularity;
      final ctrl = Offset(
        pts[i].dx * (1 - t * 0.4) + (pts[i].dx + next.dx) / 2 * (t * 0.4),
        pts[i].dy * (1 - t * 0.4) + (pts[i].dy + next.dy) / 2 * (t * 0.4),
      );
      path.quadraticBezierTo(ctrl.dx, ctrl.dy, next.dx, next.dy);
    }
    path.close();
    return path;
  }

  void _drawHorns(Canvas canvas, Offset center, double breathScale) {
    final hornProgress = ((strength - 0.25) / 0.25).clamp(0.0, 1.0);
    final w = _bodyWidth * breathScale;
    final h = _bodyHeight * breathScale;
    final hornH = 35.0 * hornProgress * breathScale + (strength > 0.5 ? 30.0 * ((strength - 0.5) / 0.5) : 0.0);

    final hornPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [_strengthColor.withValues(alpha: 0.7), _strengthColor.withValues(alpha: 0.1)],
      ).createShader(Rect.fromLTWH(center.dx - w, center.dy - h, w * 2, hornH * 2));

    // Left horn
    final leftHorn = Path()
      ..moveTo(center.dx - w * 0.22, center.dy - h * 0.55)
      ..quadraticBezierTo(
        center.dx - w * 0.38 - hornProgress * 15,
        center.dy - h * 0.55 - hornH * 0.5,
        center.dx - w * 0.28 - hornProgress * 10,
        center.dy - h * 0.55 - hornH,
      )
      ..quadraticBezierTo(
        center.dx - w * 0.18,
        center.dy - h * 0.55 - hornH * 0.4,
        center.dx - w * 0.1,
        center.dy - h * 0.52,
      )
      ..close();
    canvas.drawPath(leftHorn, hornPaint);

    // Right horn
    final rightHorn = Path()
      ..moveTo(center.dx + w * 0.22, center.dy - h * 0.55)
      ..quadraticBezierTo(
        center.dx + w * 0.38 + hornProgress * 15,
        center.dy - h * 0.55 - hornH * 0.5,
        center.dx + w * 0.28 + hornProgress * 10,
        center.dy - h * 0.55 - hornH,
      )
      ..quadraticBezierTo(
        center.dx + w * 0.18,
        center.dy - h * 0.55 - hornH * 0.4,
        center.dx + w * 0.1,
        center.dy - h * 0.52,
      )
      ..close();
    canvas.drawPath(rightHorn, hornPaint);

    // Horn glow tips
    _drawGlow(
      canvas,
      Offset(center.dx - w * 0.28 - hornProgress * 10, center.dy - h * 0.55 - hornH),
      6 * hornProgress,
      _strengthGlow.withValues(alpha: 0.6),
      blur: 8,
    );
    _drawGlow(
      canvas,
      Offset(center.dx + w * 0.28 + hornProgress * 10, center.dy - h * 0.55 - hornH),
      6 * hornProgress,
      _strengthGlow.withValues(alpha: 0.6),
      blur: 8,
    );
  }

  void _drawWings(Canvas canvas, Size size, Offset center, double breathScale) {
    final wingProgress = ((strength - 0.5) / 0.5).clamp(0.0, 1.0);
    final w = _bodyWidth * breathScale;
    final h = _bodyHeight * breathScale;

    final flapOffset = sin(breathValue * pi * 2) * 12 * wingProgress;

    final wingColor = _strengthColor.withValues(alpha: 0.15 + wingProgress * 0.2);
    final wingEdge = _strengthGlow.withValues(alpha: 0.3 + wingProgress * 0.3);

    // Left wing
    final leftWing = Path()
      ..moveTo(center.dx - w * 0.55, center.dy - h * 0.1)
      ..cubicTo(
        center.dx - w * 1.1 - wingProgress * 60,
        center.dy - h * 0.5 - flapOffset,
        center.dx - w * 1.8 - wingProgress * 80,
        center.dy - h * 0.6 - flapOffset * 0.8,
        center.dx - w * 2.0 - wingProgress * 90,
        center.dy - h * 0.1,
      )
      ..cubicTo(
        center.dx - w * 1.6 - wingProgress * 60,
        center.dy + h * 0.3,
        center.dx - w * 1.0 - wingProgress * 20,
        center.dy + h * 0.35,
        center.dx - w * 0.5,
        center.dy + h * 0.2,
      )
      ..close();

    // Right wing
    final rightWing = Path()
      ..moveTo(center.dx + w * 0.55, center.dy - h * 0.1)
      ..cubicTo(
        center.dx + w * 1.1 + wingProgress * 60,
        center.dy - h * 0.5 - flapOffset,
        center.dx + w * 1.8 + wingProgress * 80,
        center.dy - h * 0.6 - flapOffset * 0.8,
        center.dx + w * 2.0 + wingProgress * 90,
        center.dy - h * 0.1,
      )
      ..cubicTo(
        center.dx + w * 1.6 + wingProgress * 60,
        center.dy + h * 0.3,
        center.dx + w * 1.0 + wingProgress * 20,
        center.dy + h * 0.35,
        center.dx + w * 0.5,
        center.dy + h * 0.2,
      )
      ..close();

    final wingPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, 0),
        radius: 1.5,
        colors: [wingColor, wingEdge.withValues(alpha: 0.05)],
      ).createShader(Rect.fromCenter(center: center, width: size.width, height: size.height));

    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(rightWing, wingPaint);

    // Wing membrane veins
    _drawWingVeins(canvas, center, w, h, wingProgress, flapOffset, isLeft: true);
    _drawWingVeins(canvas, center, w, h, wingProgress, flapOffset, isLeft: false);
  }

  void _drawWingVeins(Canvas canvas, Offset center, double w, double h,
      double progress, double flapOffset, {required bool isLeft}) {
    final sign = isLeft ? -1.0 : 1.0;
    final paint = Paint()
      ..color = _strengthGlow.withValues(alpha: 0.2 * progress)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final baseX = center.dx + sign * w * 0.55;
    final baseY = center.dy - h * 0.05;

    for (int i = 0; i < 4; i++) {
      final t = (i + 1) / 5.0;
      final vein = Path()
        ..moveTo(baseX, baseY)
        ..quadraticBezierTo(
          center.dx + sign * (w * 1.2 + progress * 50) * t,
          center.dy - h * (0.3 + t * 0.3) - flapOffset * t,
          center.dx + sign * (w * 1.5 + progress * 70) * t,
          center.dy + h * (0.1 - t * 0.2) - flapOffset * t * 0.5,
        );
      canvas.drawPath(vein, paint);
    }
  }

  void _drawArmor(Canvas canvas, Offset center, double breathScale) {
    final armorProgress = ((strength - 0.5) / 0.25).clamp(0.0, 1.0);
    final w = _bodyWidth * breathScale;
    final h = _bodyHeight * breathScale;

    final armorPaint = Paint()
      ..color = _strengthColor.withValues(alpha: 0.2 * armorProgress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Shoulder plates
    for (final sign in [-1.0, 1.0]) {
      final shoulderPath = Path()
        ..moveTo(center.dx + sign * w * 0.3, center.dy - h * 0.38)
        ..lineTo(center.dx + sign * w * 0.6, center.dy - h * 0.28)
        ..lineTo(center.dx + sign * w * 0.65, center.dy - h * 0.05)
        ..lineTo(center.dx + sign * w * 0.45, center.dy + h * 0.05);
      canvas.drawPath(shoulderPath, armorPaint);

      // Armor ridge glow
      canvas.drawPath(
        shoulderPath,
        Paint()
          ..color = _strengthGlow.withValues(alpha: 0.15 * armorProgress)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    // Chest plate lines
    for (int i = 0; i < 3; i++) {
      final y = center.dy - h * 0.1 + i * h * 0.12;
      final chestLine = Path()
        ..moveTo(center.dx - w * (0.35 - i * 0.05), y)
        ..lineTo(center.dx + w * (0.35 - i * 0.05), y);
      canvas.drawPath(chestLine, armorPaint);
    }
  }

  void _drawEyes(Canvas canvas, Offset center, double breathScale) {
    final w = _bodyWidth * breathScale;
    final h = _bodyHeight * breathScale;

    final eyeY = center.dy - h * 0.2;
    final eyeSpacing = w * 0.28;

    _drawEyePair(
      canvas,
      Offset(center.dx, eyeY),
      eyeSpacing,
      h * 0.09,
      _strengthGlow,
      blinkValue,
      squeeze: 1.0,
    );

    // Second eye pair for legendary
    if (strength > 0.88) {
      final secondProgress = ((strength - 0.88) / 0.12).clamp(0.0, 1.0);
      _drawEyePair(
        canvas,
        Offset(center.dx, eyeY + h * 0.18),
        eyeSpacing * 0.65,
        h * 0.065 * secondProgress,
        _strengthGlow.withValues(alpha: secondProgress),
        blinkValue,
        squeeze: 0.8,
      );
    }
  }

  void _drawEyePair(Canvas canvas, Offset eyeCenter, double spacing, double eyeH,
      Color color, double blink, {required double squeeze}) {
    final eyeW = eyeH * 1.6 * squeeze;
    final blinkScale = 1.0 - blink;
    final actualH = eyeH * blinkScale;

    if (actualH <= 0.5) return;

    for (final sign in [-1.0, 1.0]) {
      final eyePos = Offset(eyeCenter.dx + sign * spacing, eyeCenter.dy);

      // Outer glow
      _drawGlow(canvas, eyePos, eyeW * 1.6, color.withValues(alpha: 0.3 + strength * 0.3), blur: 12);

      // Eye socket (dark)
      canvas.drawOval(
        Rect.fromCenter(center: eyePos, width: eyeW * 1.2, height: actualH * 1.2),
        Paint()..color = Colors.black.withValues(alpha: 0.9),
      );

      // Iris
      canvas.drawOval(
        Rect.fromCenter(center: eyePos, width: eyeW, height: actualH),
        Paint()
          ..shader = RadialGradient(
            colors: [Colors.white.withValues(alpha: 0.9), color, color.withValues(alpha: 0.3)],
            stops: const [0.0, 0.4, 1.0],
          ).createShader(Rect.fromCenter(center: eyePos, width: eyeW, height: actualH)),
      );

      // Pupil
      canvas.drawOval(
        Rect.fromCenter(center: eyePos, width: eyeW * 0.25, height: actualH * 0.55),
        Paint()..color = Colors.black,
      );

      // Specular highlight
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(eyePos.dx - eyeW * 0.18, eyePos.dy - actualH * 0.2),
          width: eyeW * 0.18,
          height: actualH * 0.25,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.8),
      );
    }
  }

  void _drawTendrils(Canvas canvas, Offset center, double bodyR, int count, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    for (int i = 0; i < count; i++) {
      final angle = pi * 0.5 + (i - count / 2) * 0.4;
      final tendrilPath = Path()
        ..moveTo(
          center.dx + cos(angle) * bodyR * 0.7,
          center.dy + sin(angle) * bodyR * 0.7,
        )
        ..quadraticBezierTo(
          center.dx + cos(angle + 0.3) * bodyR * 1.1,
          center.dy + sin(angle + 0.3) * bodyR * 1.1 + 8,
          center.dx + cos(angle) * bodyR * 1.4,
          center.dy + sin(angle) * bodyR * 1.4 + 5,
        );
      canvas.drawPath(tendrilPath, paint);
    }
  }

  void _drawEnergyAura(Canvas canvas, Offset center, double breathScale) {
    final auraProgress = ((strength - 0.75) / 0.25).clamp(0.0, 1.0);
    final w = _bodyWidth * breathScale;
    final h = _bodyHeight * breathScale;
    final pulse = sin(time * 3) * 0.15 + 0.85;

    // Outer aura rings
    for (int i = 3; i >= 1; i--) {
      final radius = max(w, h) * (0.8 + i * 0.3) * pulse;
      _drawGlow(
        canvas,
        center,
        radius * auraProgress,
        _strengthGlow.withValues(alpha: 0.04 * i * auraProgress),
        blur: 25,
      );
    }

    // Orbiting energy sparks
    for (int i = 0; i < 8; i++) {
      final angle = time * 1.5 + (i * pi * 2 / 8);
      final orbitR = max(w, h) * 0.75 * auraProgress;
      final sparkPos = Offset(
        center.dx + cos(angle) * orbitR,
        center.dy + sin(angle) * orbitR * 0.6,
      );
      _drawGlow(canvas, sparkPos, 4 * auraProgress, _strengthGlow.withValues(alpha: 0.7 * auraProgress), blur: 6);
    }
  }

  void _drawLightning(Canvas canvas, Size size, Offset center) {
    final lightProgress = ((strength - 0.75) / 0.25).clamp(0.0, 1.0);
    if (lightProgress <= 0) return;

    final rand = Random((time * 8).toInt());
    final paint = Paint()
      ..color = _strengthGlow.withValues(alpha: 0.6 * lightProgress)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    for (int bolt = 0; bolt < 3; bolt++) {
      if (rand.nextDouble() > 0.4) continue;

      final startX = center.dx + (rand.nextDouble() - 0.5) * _bodyWidth * 2;
      final startY = center.dy - _bodyHeight * 0.4;
      final endX = startX + (rand.nextDouble() - 0.5) * 60;
      final endY = startY - 40 - rand.nextDouble() * 60;

      final boltPath = Path()..moveTo(startX, startY);
      double cx = startX;
      double cy = startY;
      final steps = 5 + rand.nextInt(4);
      for (int s = 0; s < steps; s++) {
        cx += (endX - startX) / steps + (rand.nextDouble() - 0.5) * 20;
        cy += (endY - startY) / steps + (rand.nextDouble() - 0.5) * 10;
        boltPath.lineTo(cx, cy);
      }
      canvas.drawPath(boltPath, paint);
    }
  }

  void _drawLegendaryEffects(Canvas canvas, Size size, Offset center, double breathScale) {
    final pulse = (sin(time * 4) + 1) / 2;
    final w = _bodyWidth * breathScale;
    final h = _bodyHeight * breathScale;

    // Sacred geometry — outer glow ring
    _drawGlow(canvas, center, max(w, h) * 1.5 + pulse * 20,
        const Color(0xFF00FFCC).withValues(alpha: 0.06 + pulse * 0.04), blur: 35);

    // Crown effect — energy tendrils rising up
    for (int i = 0; i < 5; i++) {
      final angle = -pi / 2 + (i - 2) * 0.35;
      final tendrilLen = (80 + pulse * 25 + i * 8);
      final topX = center.dx + cos(angle) * w * 0.35;
      final topY = center.dy - h * 0.62;

      final tendrilPath = Path()
        ..moveTo(topX, topY)
        ..quadraticBezierTo(
          topX + cos(angle + 0.2) * tendrilLen * 0.5,
          topY - tendrilLen * 0.5,
          topX + cos(angle) * tendrilLen * 0.3,
          topY - tendrilLen,
        );

      canvas.drawPath(
        tendrilPath,
        Paint()
          ..color = const Color(0xFF00FFCC).withValues(alpha: 0.5 + pulse * 0.3)
          ..strokeWidth = 2.0 - i * 0.2
          ..style = PaintingStyle.stroke
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
  }

  @override
  bool shouldRepaint(MonsterPainter old) =>
      old.strength != strength ||
      old.breathValue != breathValue ||
      old.blinkValue != blinkValue ||
      old.time != time ||
      old.isLegendary != isLegendary;
}

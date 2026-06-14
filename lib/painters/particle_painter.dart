import 'dart:math';
import 'package:flutter/material.dart';

class Particle {
  double x;
  double y;
  double vx;
  double vy;
  double size;
  double opacity;
  double life;
  double maxLife;
  Color color;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.opacity,
    required this.life,
    required this.maxLife,
    required this.color,
  });

  double get lifeFrac => life / maxLife;
}

class ParticleSystem {
  final List<Particle> particles = [];
  final Random _rand = Random();

  void update(double dt, double strength, double centerX, double centerY, Color color) {
    // Remove dead particles
    particles.removeWhere((p) => p.life <= 0);

    // Update existing
    for (final p in particles) {
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy -= 18 * dt; // float up
      p.life -= dt;
      p.opacity = (p.life / p.maxLife).clamp(0.0, 1.0);
      p.vx += (_rand.nextDouble() - 0.5) * 15 * dt;
    }

    // Spawn new particles based on strength
    final spawnRate = strength * 18;
    final toSpawn = (spawnRate * dt).floor() + (_rand.nextDouble() < (spawnRate * dt) % 1 ? 1 : 0);

    for (int i = 0; i < toSpawn && particles.length < 120; i++) {
      _spawnParticle(centerX, centerY, color, strength);
    }
  }

  void _spawnParticle(double cx, double cy, Color color, double strength) {
    final angle = _rand.nextDouble() * pi * 2;
    final radius = 30 + _rand.nextDouble() * 80 * strength;
    final speed = 8 + _rand.nextDouble() * 25 * strength;
    final life = 0.8 + _rand.nextDouble() * 1.6;

    particles.add(Particle(
      x: cx + cos(angle) * radius,
      y: cy + sin(angle) * radius * 0.5,
      vx: cos(angle) * speed * 0.3 + (_rand.nextDouble() - 0.5) * 20,
      vy: -speed * 0.5 - _rand.nextDouble() * speed * 0.5,
      size: 1.5 + _rand.nextDouble() * 3.0 * strength,
      opacity: 0.6 + _rand.nextDouble() * 0.4,
      life: life,
      maxLife: life,
      color: Color.lerp(color, Colors.white, _rand.nextDouble() * 0.3)!,
    ));
  }

  void burst(double cx, double cy, Color color, {int count = 60}) {
    for (int i = 0; i < count; i++) {
      final angle = _rand.nextDouble() * pi * 2;
      final speed = 40 + _rand.nextDouble() * 120;
      final life = 0.6 + _rand.nextDouble() * 1.2;
      particles.add(Particle(
        x: cx,
        y: cy,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        size: 2 + _rand.nextDouble() * 5,
        opacity: 1.0,
        life: life,
        maxLife: life,
        color: Color.lerp(color, Colors.white, _rand.nextDouble() * 0.5)!,
      ));
    }
  }

  void clear() => particles.clear();
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;

  const ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      if (p.opacity <= 0) continue;

      final paint = Paint()
        ..color = p.color.withAlpha((p.opacity * 200).round())
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.size * 0.8);

      canvas.drawCircle(Offset(p.x, p.y), p.size, paint);

      // Bright core
      canvas.drawCircle(
        Offset(p.x, p.y),
        p.size * 0.4,
        Paint()..color = Colors.white.withAlpha((p.opacity * 180).round()),
      );
    }
  }

  @override
  bool shouldRepaint(ParticlePainter old) => true;
}

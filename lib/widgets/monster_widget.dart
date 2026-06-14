import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../painters/monster_painter.dart';
import '../painters/fog_painter.dart';
import '../painters/particle_painter.dart';
import '../models/password_strength.dart';
import '../theme/app_theme.dart';

class MonsterWidget extends StatefulWidget {
  final PasswordStrength strength;
  final double rawScore;

  const MonsterWidget({
    super.key,
    required this.strength,
    required this.rawScore,
  });

  @override
  State<MonsterWidget> createState() => _MonsterWidgetState();
}

class _MonsterWidgetState extends State<MonsterWidget> with TickerProviderStateMixin {
  late AnimationController _breathController;
  late AnimationController _blinkController;
  late AnimationController _strengthController;
  late Ticker _ticker;

  double _displayStrength = 0.0;
  double _time = 0.0;

  final ParticleSystem _particles = ParticleSystem();

  @override
  void initState() {
    super.initState();

    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
    );

    _strengthController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _blinkController.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _blinkController.reverse();
      }
      if (s == AnimationStatus.dismissed) {
        _scheduleNextBlink();
      }
    });

    _scheduleNextBlink();

    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      setState(() {
        _time = elapsed.inMilliseconds / 1000.0;
        _particles.update(
          0.016,
          _displayStrength,
          MediaQuery.sizeOf(context).width / 2,
          MediaQuery.sizeOf(context).height * 0.42,
          widget.strength.glowColor,
        );
      });
    });
    _ticker.start();
  }

  Future<void> _scheduleNextBlink() async {
    final delay = 2000 + Random().nextInt(3500);
    await Future.delayed(Duration(milliseconds: delay));
    if (mounted && !_blinkController.isAnimating) {
      _blinkController.forward();
    }
  }

  @override
  void didUpdateWidget(MonsterWidget old) {
    super.didUpdateWidget(old);
    if (old.rawScore != widget.rawScore) {
      _animateStrengthTo(widget.rawScore);
    }
    if (old.strength.level != widget.strength.level &&
        widget.strength.level == StrengthLevel.legendary) {
      _particles.burst(
        200, 350,
        widget.strength.glowColor,
        count: 80,
      );
    }
  }

  void _animateStrengthTo(double target) {
    final from = _displayStrength;
    _strengthController.reset();

    _strengthController.addListener(() {
      if (mounted) {
        setState(() {
          _displayStrength = lerpDouble(from, target, _strengthController.value)!;
        });
      }
    });

    _strengthController.forward();
  }

  @override
  void dispose() {
    _breathController.dispose();
    _blinkController.dispose();
    _strengthController.dispose();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final fogColor = widget.strength.color.withAlpha(180);

    return AnimatedBuilder(
      animation: Listenable.merge([_breathController, _blinkController]),
      builder: (context, _) {
        final blinkVal = Curves.easeInOut.transform(_blinkController.value);

        return SizedBox.expand(
          child: Stack(
          children: [
            // Ambient radial glow on background
            if (_displayStrength > 0.05)
              Positioned.fill(
                child: _buildAmbientGlow(),
              ),

            // Fog bottom layer
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: size.height * 0.55,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: FogPainter(
                    time: _time,
                    fogColor: fogColor,
                    intensity: 0.6 + _displayStrength * 0.6,
                  ),
                ),
              ),
            ),

            // Particles layer
            if (_displayStrength > 0.15)
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: ParticlePainter(particles: _particles.particles),
                  ),
                ),
              ),

            // Monster body
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: MonsterPainter(
                    strength: _displayStrength,
                    breathValue: _breathController.value,
                    blinkValue: blinkVal,
                    time: _time,
                    isLegendary: widget.strength.level == StrengthLevel.legendary,
                  ),
                ),
              ),
            ),

            // Shake overlay for legendary
            if (widget.strength.level == StrengthLevel.legendary)
              Positioned.fill(
                child: _buildLegendaryScreenFx(),
              ),
          ],
          ),
        );
      },
    );
  }

  Widget _buildAmbientGlow() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.1),
          radius: 0.7,
          colors: [
            widget.strength.glowColor.withAlpha(((_displayStrength * 18).round()).clamp(0, 255)),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _buildLegendaryScreenFx() {
    final pulse = (sin(_time * 3) + 1) / 2;
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.1),
            radius: 1.2,
            colors: [
              Colors.transparent,
              AppColors.legendary.withAlpha(((0.04 + pulse * 0.03) * 255).round()),
            ],
          ),
        ),
      ),
    );
  }
}

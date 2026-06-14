import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LegendaryOverlay extends StatefulWidget {
  final VoidCallback onComplete;

  const LegendaryOverlay({super.key, required this.onComplete});

  @override
  State<LegendaryOverlay> createState() => _LegendaryOverlayState();
}

class _LegendaryOverlayState extends State<LegendaryOverlay>
    with TickerProviderStateMixin {
  late AnimationController _masterController;
  late AnimationController _shakeController;
  late AnimationController _pulseController;

  late Animation<double> _flashAnim;
  late Animation<double> _textAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    _masterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _flashAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.85), weight: 8),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 0.0), weight: 12),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.5), weight: 6),
      TweenSequenceItem(tween: Tween(begin: 0.5, end: 0.0), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 64),
    ]).animate(CurvedAnimation(parent: _masterController, curve: Curves.linear));

    _textAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 40),
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0),
        weight: 20,
      ),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(parent: _masterController, curve: Curves.easeOut));

    _shakeAnim = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    _pulseAnim = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _startSequence();
  }

  Future<void> _startSequence() async {
    _masterController.forward();

    // Screen shake bursts
    for (int i = 0; i < 5; i++) {
      await Future.delayed(Duration(milliseconds: 80 + i * 60));
      if (mounted) _shakeController.forward(from: 0);
    }

    await Future.delayed(const Duration(milliseconds: 3200));
    if (mounted) widget.onComplete();
  }

  @override
  void dispose() {
    _masterController.dispose();
    _shakeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_masterController, _shakeController, _pulseController]),
      builder: (context, _) {
        final shakeX = _shakeAnim.value * 6;
        final shakeY = sin(_shakeAnim.value * pi) * 4;

        return Stack(
          children: [
            // Flash overlay
            if (_flashAnim.value > 0)
              Positioned.fill(
                child: Container(
                  color: AppColors.legendary.withAlpha((_flashAnim.value * 255).round()),
                ),
              ),

            // Fog explosion rings
            if (_masterController.value > 0.05)
              Positioned.fill(child: _buildExplosionRings()),

            // Main content with shake
            Positioned.fill(
              child: Transform.translate(
                offset: Offset(shakeX, shakeY),
                child: _buildMainContent(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildExplosionRings() {
    final progress = (_masterController.value * 3).clamp(0.0, 1.0);
    return CustomPaint(
      painter: _RingExplosionPainter(progress: progress),
    );
  }

  Widget _buildMainContent() {
    if (_textAnim.value <= 0) return const SizedBox.shrink();

    return Center(
      child: Opacity(
        opacity: _textAnim.value,
        child: Transform.scale(
          scale: _pulseAnim.value,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Rune decoration top
              _buildRuneRow(),
              const SizedBox(height: 24),

              // Main title
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    AppColors.legendary,
                    Color(0xFFFFFFFF),
                    AppColors.legendary,
                  ],
                  stops: [0.0, 0.5, 1.0],
                ).createShader(bounds),
                child: Text(
                  'PASSWORD',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 12,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: AppColors.legendary.withAlpha(200),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),

              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [AppColors.legendaryGlow, AppColors.legendaryAlt],
                ).createShader(bounds),
                child: const Text(
                  'MASTERED',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 10,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Sub text
              Text(
                'THE BEAST IS UNLEASHED',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 6,
                  color: AppColors.textSecondary.withAlpha(200),
                ),
              ),

              const SizedBox(height: 24),
              _buildRuneRow(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRuneRow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRuneGlyph('⬖'),
        const SizedBox(width: 8),
        _buildRuneGlyph('✦'),
        const SizedBox(width: 8),
        _buildRuneGlyph('⬗'),
      ],
    );
  }

  Widget _buildRuneGlyph(String glyph) {
    return Text(
      glyph,
      style: TextStyle(
        fontSize: 18,
        color: AppColors.legendary.withAlpha(180),
        shadows: [
          Shadow(color: AppColors.legendary.withAlpha(200), blurRadius: 12),
        ],
      ),
    );
  }
}

class _RingExplosionPainter extends CustomPainter {
  final double progress;
  const _RingExplosionPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    for (int i = 0; i < 4; i++) {
      final t = (progress - i * 0.15).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final radius = t * size.width * 0.8;
      final opacity = (1 - t) * 0.4;

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = AppColors.legendary.withAlpha((opacity * 255).round())
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * (1 - t)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
  }

  @override
  bool shouldRepaint(_RingExplosionPainter old) => old.progress != progress;
}

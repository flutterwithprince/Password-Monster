import 'package:flutter/material.dart';
import '../painters/crystal_painter.dart';
import '../models/password_strength.dart';
import '../theme/app_theme.dart';

class PowerMeter extends StatefulWidget {
  final PasswordStrength strength;
  final double rawScore;

  const PowerMeter({
    super.key,
    required this.strength,
    required this.rawScore,
  });

  @override
  State<PowerMeter> createState() => _PowerMeterState();
}

class _PowerMeterState extends State<PowerMeter>
    with TickerProviderStateMixin {
  late AnimationController _timeController;
  late AnimationController _fillController;
  late Animation<double> _fillAnimation;

  @override
  void initState() {
    super.initState();

    _timeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();

    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fillAnimation = Tween<double>(begin: 0.0, end: 0.0).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(PowerMeter old) {
    super.didUpdateWidget(old);
    if (old.rawScore != widget.rawScore) {
      _animateFill(
        (_fillAnimation.value),
        widget.rawScore,
      );
    }
  }

  void _animateFill(double from, double to) {
    _fillController.stop();
    _fillAnimation = Tween<double>(begin: from, end: to).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeOut),
    );
    _fillController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _timeController.dispose();
    _fillController.dispose();
    super.dispose();
  }

  Color get _crystalColor => widget.strength.isNotEmpty
      ? widget.strength.color
      : AppColors.textSecondary;

  Color get _glowColor => widget.strength.isNotEmpty
      ? widget.strength.glowColor
      : AppColors.textSecondary;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_timeController, _fillAnimation]),
      builder: (context, _) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 44,
              height: 90,
              child: CustomPaint(
                painter: CrystalPainter(
                  fillLevel: _fillAnimation.value,
                  crystalColor: _crystalColor,
                  glowColor: _glowColor,
                  time: _timeController.value * 60 * 2 * 3.14159,
                ),
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'MONSTER POWER',
                    style: AppTheme.titleStyle.copyWith(fontSize: 9),
                  ),
                  const SizedBox(height: 8),
                  _buildPowerBar(),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(_fillAnimation.value * 100).round()}%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _glowColor,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        _powerLabel,
                        style: TextStyle(
                          fontSize: 9,
                          color: _crystalColor,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String get _powerLabel {
    final v = _fillAnimation.value;
    if (v < 0.01) return 'DORMANT';
    if (v < 0.25) return 'AWAKENING';
    if (v < 0.5) return 'GROWING';
    if (v < 0.75) return 'RAGING';
    return 'ASCENDED';
  }

  Widget _buildPowerBar() {
    const segments = 20;
    final filled = (_fillAnimation.value * segments).round();

    return Row(
      children: List.generate(segments, (i) {
        final isActive = i < filled;
        final segColor = isActive ? _crystalColor : AppColors.card;
        final glowActive = isActive && i >= filled - 3;

        return Expanded(
          child: Container(
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: segColor,
              borderRadius: BorderRadius.circular(2),
              boxShadow: glowActive
                  ? [
                      BoxShadow(
                        color: _glowColor.withAlpha(160),
                        blurRadius: 6,
                        spreadRadius: 1,
                      )
                    ]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/password_strength.dart';
import '../theme/app_theme.dart';

class StrengthLabel extends StatefulWidget {
  final PasswordStrength strength;

  const StrengthLabel({super.key, required this.strength});

  @override
  State<StrengthLabel> createState() => _StrengthLabelState();
}

class _StrengthLabelState extends State<StrengthLabel>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _opacityAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0, 0.5)),
    );
  }

  @override
  void didUpdateWidget(StrengthLabel old) {
    super.didUpdateWidget(old);
    if (old.strength.level != widget.strength.level) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.strength.isNotEmpty) {
      return const SizedBox(height: 36);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: Opacity(
            opacity: _opacityAnim.value,
            child: _buildLabel(),
          ),
        );
      },
    );
  }

  Widget _buildLabel() {
    final isLegendary = widget.strength.level == StrengthLevel.legendary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLegendary) ...[
          _buildRune(),
          const SizedBox(width: 12),
        ],

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: widget.strength.color.withAlpha(25),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: widget.strength.color.withAlpha(100),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.strength.glowColor.withAlpha(60),
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Text(
            widget.strength.label,
            style: AppTheme.strengthLabelStyle.copyWith(
              color: widget.strength.glowColor,
              shadows: [
                Shadow(
                  color: widget.strength.glowColor.withAlpha(180),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ),

        if (isLegendary) ...[
          const SizedBox(width: 12),
          _buildRune(),
        ],
      ],
    );
  }

  Widget _buildRune() {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.legendary.withAlpha(120),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          '✦',
          style: TextStyle(
            fontSize: 10,
            color: AppColors.legendary.withAlpha(200),
          ),
        ),
      ),
    );
  }
}

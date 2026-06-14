import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const PasswordField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField>
    with SingleTickerProviderStateMixin {
  late AnimationController _focusController;
  bool _obscure = true;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _focusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _focusController,
      builder: (context, child) {
        final t = Curves.easeOut.transform(_focusController.value);
        return _buildField(t);
      },
    );
  }

  Widget _buildField(double focusT) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ENTER PASSWORD',
          style: AppTheme.titleStyle.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 10),
        Stack(
          children: [
            // Glow border
            if (_focused)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.legendary.withAlpha(
                          (focusT * 60).round(),
                        ),
                        blurRadius: 20 * focusT,
                        spreadRadius: 2 * focusT,
                      ),
                    ],
                  ),
                ),
              ),

            // Glass container
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.card.withAlpha(220),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _focused
                          ? AppColors.legendary.withAlpha(
                              (focusT * 140).round(),
                            )
                          : AppColors.textSecondary.withAlpha(40),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Lock icon
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Icon(
                          Icons.lock_outline_rounded,
                          size: 18,
                          color: _focused
                              ? AppColors.legendary.withAlpha(
                                  (120 + (focusT * 80).round()),
                                )
                              : AppColors.textSecondary.withAlpha(120),
                        ),
                      ),

                      // Text field
                      Expanded(
                        child: Focus(
                          onFocusChange: (hasFocus) {
                            setState(() => _focused = hasFocus);
                            if (hasFocus) {
                              _focusController.forward();
                            } else {
                              _focusController.reverse();
                            }
                          },
                          child: TextField(
                            controller: widget.controller,
                            obscureText: _obscure,
                            onChanged: widget.onChanged,
                            style: AppTheme.passwordStyle,
                            cursorColor: AppColors.legendary,
                            cursorWidth: 1.5,
                            decoration: InputDecoration(
                              hintText: 'Feed the monster…',
                              hintStyle: AppTheme.passwordStyle.copyWith(
                                color: AppColors.textSecondary.withAlpha(80),
                                letterSpacing: 1,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 18,
                                horizontal: 0,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Visibility toggle
                      GestureDetector(
                        onTap: () => setState(() => _obscure = !_obscure),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                            color: AppColors.textSecondary.withAlpha(120),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Animated light sweep on focus
            if (_focused)
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: true,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _LightSweep(progress: focusT),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _LightSweep extends StatefulWidget {
  final double progress;
  const _LightSweep({required this.progress});

  @override
  State<_LightSweep> createState() => _LightSweepState();
}

class _LightSweepState extends State<_LightSweep>
    with SingleTickerProviderStateMixin {
  late AnimationController _sweepController;

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _sweepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _sweepController,
      builder: (_, __) {
        final t = Curves.easeOut.transform(_sweepController.value);
        return ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(-1.5 + t * 3, 0),
            end: Alignment(-0.5 + t * 3, 0),
            colors: [
              Colors.transparent,
              Colors.white.withAlpha(18),
              Colors.transparent,
            ],
          ).createShader(bounds),
          blendMode: BlendMode.srcOver,
          child: Container(color: Colors.white.withAlpha(1)),
        );
      },
    );
  }
}

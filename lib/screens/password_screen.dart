import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/password_strength.dart';
import '../utils/password_analyzer.dart';
import '../widgets/monster_widget.dart';
import '../widgets/password_field.dart';
import '../widgets/power_meter.dart';
import '../widgets/strength_label.dart';
import '../widgets/legendary_overlay.dart';
import '../theme/app_theme.dart';

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key});

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen>
    with TickerProviderStateMixin {
  final TextEditingController _passwordController = TextEditingController();
  PasswordStrength _strength = PasswordStrength.empty;
  double _rawScore = 0.0;
  bool _showingLegendary = false;
  bool _legendaryDismissed = false;

  late AnimationController _titleController;
  late Animation<double> _titleFade;

  @override
  void initState() {
    super.initState();

    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _titleFade = CurvedAnimation(
      parent: _titleController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _onPasswordChanged(String value) {
    final newStrength = PasswordAnalyzer.analyze(value);
    final newScore = PasswordAnalyzer.analyzeRaw(value);

    setState(() {
      _strength = newStrength;
      _rawScore = newScore;

      if (newStrength.level == StrengthLevel.legendary &&
          !_showingLegendary &&
          !_legendaryDismissed) {
        _showingLegendary = true;
        HapticFeedback.heavyImpact();
      } else if (newStrength.level != StrengthLevel.legendary) {
        _legendaryDismissed = false;
        _showingLegendary = false;
      }
    });
  }

  void _onLegendaryComplete() {
    setState(() {
      _showingLegendary = false;
      _legendaryDismissed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // Background vignette
          Positioned.fill(child: _buildVignette()),

          // Main layout
          SafeArea(
            child: Column(
              children: [
                // Top title section
                _buildTitle(),

                // Monster display — takes all available space
                Expanded(
                  child: IgnorePointer(
                    ignoring: true,
                    child: MonsterWidget(
                      strength: _strength,
                      rawScore: _rawScore,
                    ),
                  ),
                ),

                // Bottom panel
                _buildBottomPanel(),
              ],
            ),
          ),

          // Legendary cinematic overlay
          if (_showingLegendary)
            Positioned.fill(
              child: Container(
                color: Colors.black.withAlpha(180),
                child: LegendaryOverlay(onComplete: _onLegendaryComplete),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVignette() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.2,
          colors: [Color(0xFF0A0A0A), Color(0xFF000000)],
          stops: [0.4, 1.0],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return FadeTransition(
      opacity: _titleFade,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Column(
          children: [
            Text('PASSWORD MONSTER', style: AppTheme.titleStyle),
            const SizedBox(height: 6),
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [
                  AppColors.textSecondary.withAlpha(180),
                  AppColors.textPrimary,
                  AppColors.textSecondary.withAlpha(180),
                ],
                stops: const [0.0, 0.5, 1.0],
              ).createShader(bounds),
              child: Text('FEED THE MONSTER', style: AppTheme.feedStyle),
            ),

            // Decorative line
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.textSecondary.withAlpha(60),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    '✦',
                    style: TextStyle(
                      fontSize: 8,
                      color: AppColors.textSecondary.withAlpha(100),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.textSecondary.withAlpha(60),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: AppColors.surface.withAlpha(220),
        border: Border(
          top: BorderSide(
            color: _strength.isNotEmpty
                ? _strength.color.withAlpha(50)
                : AppColors.textSecondary.withAlpha(20),
            width: 1.0,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: _strength.isNotEmpty
                ? _strength.glowColor.withAlpha(20)
                : Colors.transparent,
            blurRadius: 30,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Strength label
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: StrengthLabel(
              key: ValueKey(_strength.level),
              strength: _strength,
            ),
          ),

          const SizedBox(height: 14),

          // Password input
          PasswordField(
            controller: _passwordController,
            onChanged: _onPasswordChanged,
          ),

          const SizedBox(height: 16),

          // Power meter / crystal
          PowerMeter(strength: _strength, rawScore: _rawScore),

          const SizedBox(height: 8),

          // Requirement hints
          if (_strength.isNotEmpty) _buildHints(),
        ],
      ),
    );
  }

  Widget _buildHints() {
    final password = _passwordController.text;
    final hints = <_Hint>[
      _Hint(label: '8+ chars', met: password.length >= 8),
      _Hint(label: 'A–Z', met: RegExp(r'[A-Z]').hasMatch(password)),
      _Hint(label: '0–9', met: RegExp(r'[0-9]').hasMatch(password)),
      _Hint(
        label: r'!@#',
        met: RegExp(
          r"""[!@#$%^&*()\-_=+\[\]{};:'",./<>?\\|`~]""",
        ).hasMatch(password),
      ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: hints.map((h) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: h.met ? _strength.color.withAlpha(30) : Colors.transparent,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: h.met
                    ? _strength.color.withAlpha(100)
                    : AppColors.textSecondary.withAlpha(40),
                width: 0.8,
              ),
            ),
            child: Text(
              h.label,
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 1,
                color: h.met
                    ? _strength.glowColor.withAlpha(220)
                    : AppColors.textSecondary.withAlpha(80),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _Hint {
  final String label;
  final bool met;
  const _Hint({required this.label, required this.met});
}

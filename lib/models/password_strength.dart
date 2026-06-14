import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum StrengthLevel { empty, weak, medium, strong, legendary }

class PasswordStrength {
  final StrengthLevel level;
  final double score;
  final String label;
  final Color color;
  final Color glowColor;

  const PasswordStrength({
    required this.level,
    required this.score,
    required this.label,
    required this.color,
    required this.glowColor,
  });

  static const PasswordStrength empty = PasswordStrength(
    level: StrengthLevel.empty,
    score: 0.0,
    label: '',
    color: Colors.transparent,
    glowColor: Colors.transparent,
  );

  static const PasswordStrength weak = PasswordStrength(
    level: StrengthLevel.weak,
    score: 0.15,
    label: 'WEAK',
    color: AppColors.weak,
    glowColor: AppColors.weakGlow,
  );

  static const PasswordStrength medium = PasswordStrength(
    level: StrengthLevel.medium,
    score: 0.45,
    label: 'MEDIUM',
    color: AppColors.medium,
    glowColor: AppColors.mediumGlow,
  );

  static const PasswordStrength strong = PasswordStrength(
    level: StrengthLevel.strong,
    score: 0.75,
    label: 'STRONG',
    color: AppColors.strong,
    glowColor: AppColors.strongGlow,
  );

  static const PasswordStrength legendary = PasswordStrength(
    level: StrengthLevel.legendary,
    score: 1.0,
    label: 'LEGENDARY',
    color: AppColors.legendary,
    glowColor: AppColors.legendaryGlow,
  );

  bool get isNotEmpty => level != StrengthLevel.empty;
}

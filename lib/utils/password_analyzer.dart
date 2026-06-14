import '../models/password_strength.dart';

class PasswordAnalyzer {
  static PasswordStrength analyze(String password) {
    if (password.isEmpty) return PasswordStrength.empty;

    double score = _calculateScore(password);

    if (score < 0.25) return PasswordStrength.weak;
    if (score < 0.55) return PasswordStrength.medium;
    if (score < 0.80) return PasswordStrength.strong;
    return PasswordStrength.legendary;
  }

  static double analyzeRaw(String password) {
    if (password.isEmpty) return 0.0;
    return _calculateScore(password).clamp(0.0, 1.0);
  }

  static double _calculateScore(String password) {
    double score = 0.0;
    final len = password.length;

    // Length scoring (up to 40 pts)
    if (len >= 4) score += 0.08;
    if (len >= 6) score += 0.08;
    if (len >= 8) score += 0.08;
    if (len >= 10) score += 0.08;
    if (len >= 12) score += 0.08;
    if (len >= 16) score += 0.06;
    if (len >= 20) score += 0.06;

    // Character variety (up to 30 pts)
    final hasLower = RegExp(r'[a-z]').hasMatch(password);
    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasDigit = RegExp(r'[0-9]').hasMatch(password);
    final hasSpecial = RegExp(r"""[!@#$%^&*()\-_=+\[\]{};:'",./<>?\\|`~]""").hasMatch(password);

    if (hasLower) score += 0.05;
    if (hasUpper) score += 0.08;
    if (hasDigit) score += 0.08;
    if (hasSpecial) score += 0.12;

    // Combination bonuses (up to 20 pts)
    int typeCount = [hasLower, hasUpper, hasDigit, hasSpecial].where((v) => v).length;
    if (typeCount >= 2) score += 0.05;
    if (typeCount >= 3) score += 0.08;
    if (typeCount >= 4) score += 0.10;

    // Uniqueness bonus (up to 10 pts)
    final uniqueChars = password.split('').toSet().length;
    final uniqueRatio = uniqueChars / len;
    score += uniqueRatio * 0.10;

    // Penalty for simple patterns
    if (_isCommonPassword(password)) score *= 0.3;
    if (_hasKeyboardPattern(password)) score *= 0.7;
    if (_hasRepeatingChars(password)) score *= 0.8;

    return score.clamp(0.0, 1.0);
  }

  static bool _isCommonPassword(String password) {
    const common = [
      'password', '123456', 'qwerty', 'abc123', 'letmein',
      'monkey', 'dragon', 'master', 'iloveyou', 'sunshine',
      '111111', 'admin', 'welcome', 'login', 'pass',
    ];
    return common.contains(password.toLowerCase());
  }

  static bool _hasKeyboardPattern(String password) {
    const patterns = ['qwerty', 'asdfgh', 'zxcvbn', '123456', '098765'];
    final lower = password.toLowerCase();
    for (final pattern in patterns) {
      if (lower.contains(pattern)) return true;
    }
    return false;
  }

  static bool _hasRepeatingChars(String password) {
    if (password.length < 3) return false;
    for (int i = 0; i < password.length - 2; i++) {
      if (password[i] == password[i + 1] && password[i] == password[i + 2]) {
        return true;
      }
    }
    return false;
  }
}

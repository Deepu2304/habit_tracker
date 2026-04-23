import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ── SOUND ENGINE ─────────────────────────────────────────────────
class SoundEngine {
  static final SoundEngine _i = SoundEngine._();
  factory SoundEngine() => _i;
  SoundEngine._();
  bool enabled = true;
  void tap() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }

  void complete() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }

  void swipe() {
    if (!enabled) return;
    HapticFeedback.selectionClick();
  }

  void nav() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }
}

// ── THEME ENGINE ─────────────────────────────────────────────────
enum AppThemeMode { light, dark, auto }

class HabifyTheme extends ChangeNotifier {
  static final HabifyTheme _i = HabifyTheme._();
  factory HabifyTheme() => _i;
  HabifyTheme._();

  Color _accent = const Color(0xFF52C9A0);
  AppThemeMode _themeMode = AppThemeMode.light;
  String _userName = 'Your Name';
  String _userEmail = 'you@email.com';

  // Storage callbacks — wired from main.dart
  Function(Color accent, String mode)? onThemeChanged;
  Function(String name, String email)? onUserChanged;

  Color get accent => _accent;
  AppThemeMode get themeMode => _themeMode;
  String get userName => _userName;
  String get userEmail => _userEmail;

  ThemeMode get materialThemeMode {
    switch (_themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.auto:
        return ThemeMode.system;
    }
  }

  bool isDarkContext(BuildContext ctx) {
    if (_themeMode == AppThemeMode.auto) {
      return MediaQuery.of(ctx).platformBrightness == Brightness.dark;
    }
    return _themeMode == AppThemeMode.dark;
  }

  void setAccent(Color c) {
    _accent = c;
    onThemeChanged?.call(c, _themeMode.name);
    notifyListeners();
  }

  void setThemeMode(AppThemeMode m) {
    _themeMode = m;
    onThemeChanged?.call(_accent, m.name);
    notifyListeners();
  }

  void setUser(String n, String e) {
    _userName = n;
    _userEmail = e;
    onUserChanged?.call(n, e);
    notifyListeners();
  }

  Color bg(bool dark) =>
      dark ? const Color(0xFF0F1117) : const Color(0xFFF0F7F4);
  Color surface(bool dark) => dark ? const Color(0xFF1A1F2E) : Colors.white;
  Color cardBg(bool dark) => dark
      ? const Color(0xFF1E2535).withOpacity(0.9)
      : Colors.white.withOpacity(0.9);
  Color textPri(bool dark) =>
      dark ? const Color(0xFFF0F7F4) : const Color(0xFF1A2E25);
  Color textSec(bool dark) =>
      dark ? const Color(0xFF7A8FA6) : const Color(0xFF8E9E98);
  Color divider(bool dark) =>
      dark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.07);
  Color glassBorder(bool dark) =>
      dark ? Colors.white.withOpacity(0.12) : Colors.white.withOpacity(0.7);
  List<Color> headerGradient(bool dark) => dark
      ? [_accent.withOpacity(0.3), _accent.withOpacity(0.05)]
      : [_accent.withOpacity(0.2), _accent.withOpacity(0.03)];

  static const themeColors = [
    Color(0xFF52C9A0),
    Color(0xFF4ECDC4),
    Color(0xFF45B7D1),
    Color(0xFF7C5CFC),
    Color(0xFFB19CD9),
    Color(0xFF6BCB77),
    Color(0xFFFFB347),
    Color(0xFFE879A0),
  ];
}

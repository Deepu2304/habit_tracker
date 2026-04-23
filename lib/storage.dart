import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HabifyStorage {
  static final HabifyStorage _i = HabifyStorage._();
  factory HabifyStorage() => _i;
  HabifyStorage._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Habits ──────────────────────────────────────────────────
  Future<void> saveHabits(List<Map<String, dynamic>> habits) async {
    try {
      final encoded = habits.map((h) {
        final copy = Map<String, dynamic>.from(h);
        if (copy['color'] is Color) {
          copy['color'] = (copy['color'] as Color).value;
        }
        return copy;
      }).toList();
      await _prefs?.setString('habits', jsonEncode(encoded));
    } catch (e) {
      debugPrint('saveHabits error: $e');
    }
  }

  List<Map<String, dynamic>> loadHabits() {
    try {
      final raw = _prefs?.getString('habits');
      if (raw == null) return [];
      final decoded = jsonDecode(raw) as List;
      return decoded.map((h) {
        final map = Map<String, dynamic>.from(h as Map);
        if (map['color'] is int) map['color'] = Color(map['color'] as int);
        map['progress'] = (map['progress'] as num?)?.toDouble() ?? 0.0;
        map['locked'] = (map['locked'] as num?)?.toDouble() ?? 0.0;
        map['goal'] = (map['goal'] as num?)?.toDouble() ?? 1.0;
        map['done'] = map['done'] as bool? ?? false;
        map['streak'] = map['streak'] as int? ?? 0;
        return map;
      }).toList();
    } catch (e) {
      debugPrint('loadHabits error: $e');
      return [];
    }
  }

  // ── Theme ───────────────────────────────────────────────────
  Future<void> saveTheme({
    required int accentColor,
    required String mode,
  }) async {
    await _prefs?.setInt('accent_color', accentColor);
    await _prefs?.setString('theme_mode', mode);
  }

  int? get savedAccent => _prefs?.getInt('accent_color');
  String? get savedMode => _prefs?.getString('theme_mode');

  // ── Mood logs ───────────────────────────────────────────────
  Future<void> saveMoodLog(String mood, String note, DateTime date) async {
    try {
      final logs = loadMoodLogs();
      logs.add({'mood': mood, 'note': note, 'date': date.toIso8601String()});
      await _prefs?.setString('mood_logs', jsonEncode(logs));
    } catch (e) {
      debugPrint('saveMoodLog error: $e');
    }
  }

  List<Map<String, dynamic>> loadMoodLogs() {
    try {
      final raw = _prefs?.getString('mood_logs');
      if (raw == null) return [];
      final decoded = jsonDecode(raw) as List;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  // ── User ────────────────────────────────────────────────────
  Future<void> saveUser(String name, String email) async {
    await _prefs?.setString('user_name', name);
    await _prefs?.setString('user_email', email);
  }

  String get userName => _prefs?.getString('user_name') ?? '';
  String get userEmail => _prefs?.getString('user_email') ?? '';

  Future<void> clearAll() async => _prefs?.clear();
}

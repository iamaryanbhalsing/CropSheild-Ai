import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/local_database.dart';

class ThemeNotifier extends StateNotifier<ThemeMode> {
  final LocalDatabaseService _localDb;

  ThemeNotifier(this._localDb) : super(ThemeMode.light) {
    _loadTheme();
  }

  void _loadTheme() {
    final isDark = _localDb.getSetting('dark_mode') ?? false;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggleTheme() async {
    final isDark = state == ThemeMode.dark;
    state = isDark ? ThemeMode.light : ThemeMode.dark;
    await _localDb.saveSetting('dark_mode', !isDark);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  final localDb = ref.watch(localDatabaseProvider);
  return ThemeNotifier(localDb);
});

class AutoPlayVoiceNotifier extends StateNotifier<bool> {
  final LocalDatabaseService _localDb;

  AutoPlayVoiceNotifier(this._localDb) : super(true) {
    _loadPreference();
  }

  void _loadPreference() {
    state = _localDb.getSetting('auto_play_voice') ?? true;
  }

  Future<void> toggle() async {
    state = !state;
    await _localDb.saveSetting('auto_play_voice', state);
  }
}

final autoPlayVoiceProvider = StateNotifierProvider<AutoPlayVoiceNotifier, bool>((ref) {
  final localDb = ref.watch(localDatabaseProvider);
  return AutoPlayVoiceNotifier(localDb);
});

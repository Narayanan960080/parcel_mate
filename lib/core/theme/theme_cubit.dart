import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- State ---
class ThemeState {
  final ThemeMode themeMode;
  const ThemeState(this.themeMode);

  bool get isDark => themeMode == ThemeMode.dark;
}

// --- Cubit ---
class ThemeCubit extends Cubit<ThemeState> {
  static const _key = 'app_theme_mode';

  ThemeCubit() : super(const ThemeState(ThemeMode.light));

  /// Load saved preference on startup
  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMode = prefs.getString(_key);
    if (savedMode == 'light') {
      emit(const ThemeState(ThemeMode.light));
    } else if (savedMode == 'dark') {
      emit(const ThemeState(ThemeMode.dark));
    } else {
      // No preference saved — default to light theme
      emit(const ThemeState(ThemeMode.light));
    }
  }

  /// Toggle between dark and light (system counts as light for toggle purposes)
  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (state.themeMode == ThemeMode.dark) {
      emit(const ThemeState(ThemeMode.light));
      await prefs.setString(_key, 'light');
    } else {
      emit(const ThemeState(ThemeMode.dark));
      await prefs.setString(_key, 'dark');
    }
  }

  /// Explicitly set theme mode
  Future<void> setTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    emit(ThemeState(mode));
    await prefs.setString(_key, mode == ThemeMode.dark ? 'dark' : 'light');
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The global provider for ThemeMode.
/// Using [AsyncNotifier] ensures that we handle the asynchronous disk read
/// from SharedPreferences during app startup.
final themeModeProvider = AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(
    () => ThemeModeNotifier());

class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  static const String _key = 'theme_mode';

  @override
  Future<ThemeMode> build() async {
    // 1. Perform the async read from local storage
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_key) ?? ThemeMode.system.index;

    // 2. Return the initial state
    return ThemeMode.values[themeIndex];
  }

  /// Sets the theme and persists it to local storage.
  Future<void> setThemeMode(ThemeMode mode) async {
    // Update local state immediately for a snappy UI experience
    state = AsyncValue.data(mode);

    // Persist the choice to disk
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, mode.index);
  }

  /// Toggles between Light and Dark mode.
  /// If the current mode is 'System', it defaults to Light for the first toggle.
  void toggleTheme() {
    final currentMode = state.value ?? ThemeMode.system;

    if (currentMode == ThemeMode.dark) {
      setThemeMode(ThemeMode.light);
    } else {
      setThemeMode(ThemeMode.dark);
    }
  }
}

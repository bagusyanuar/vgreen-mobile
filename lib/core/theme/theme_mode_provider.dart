import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Holds the active [ThemeMode] for the application, defaulting to light mode.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light;

  /// Switches between [ThemeMode.light] and [ThemeMode.dark].
  void toggle({required bool isDark}) {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  /// Explicitly sets the active [ThemeMode].
  void setThemeMode(ThemeMode mode) {
    state = mode;
  }
}

/// Global provider controlling light/dark theme mode.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

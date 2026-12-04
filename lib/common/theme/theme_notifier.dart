import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends ValueNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.system);

  static final ThemeNotifier shared = ThemeNotifier();

  static const String _preferenceKey = 'theme_mode';

  Future<void> load() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? savedMode = preferences.getString(_preferenceKey);
    value = switch (savedMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setMode(final ThemeMode mode) async {
    value = mode;
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(_preferenceKey, mode.name);
  }
}

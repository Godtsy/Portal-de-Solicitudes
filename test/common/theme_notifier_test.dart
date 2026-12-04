import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_portal/common/theme/theme_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sin preferencia guardada usa el modo del sistema', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final ThemeNotifier notifier = ThemeNotifier();

    await notifier.load();

    expect(notifier.value, ThemeMode.system);
  });

  test('guarda el modo oscuro y lo restaura', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final ThemeNotifier notifier = ThemeNotifier();

    await notifier.setMode(ThemeMode.dark);

    final ThemeNotifier reloaded = ThemeNotifier();
    await reloaded.load();

    expect(reloaded.value, ThemeMode.dark);
  });

  test('guarda el modo claro y lo restaura', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final ThemeNotifier notifier = ThemeNotifier();

    await notifier.setMode(ThemeMode.light);

    final ThemeNotifier reloaded = ThemeNotifier();
    await reloaded.load();

    expect(reloaded.value, ThemeMode.light);
  });
}

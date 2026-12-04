import 'package:flutter/material.dart';

import 'common/theme/theme_notifier.dart';
import 'common/translation/app_translations.dart';
import 'request_portal.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeNotifier.shared.load();
  await AppTranslations.loadSavedLocale();
  runApp(const RequestPortal());
}

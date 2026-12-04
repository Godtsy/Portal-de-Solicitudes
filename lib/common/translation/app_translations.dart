import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppTranslations {
  const AppTranslations(this._values);

  final Map<String, String> _values;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('en'),
  ];

  static final ValueNotifier<Locale> locale =
      ValueNotifier<Locale>(supportedLocales.first);

  static const String _languageKey = 'language_code';

  static const LocalizationsDelegate<AppTranslations> delegate =
      _AppTranslationsDelegate();

  static AppTranslations? maybeOf(final BuildContext context) =>
      Localizations.of<AppTranslations>(context, AppTranslations);

  static AppTranslations of(final BuildContext context) {
    final AppTranslations? translations = maybeOf(context);
    assert(
      translations != null,
      'AppTranslations no encontrado. ¿Falta AppTranslations.delegate?',
    );
    return translations!;
  }

  static Future<void> loadSavedLocale() async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();
    final String? savedCode = preferences.getString(_languageKey);
    for (final Locale supported in supportedLocales) {
      if (supported.languageCode == savedCode) {
        locale.value = supported;
        break;
      }
    }
  }

  static Future<void> setLocale(final Locale newLocale) async {
    locale.value = newLocale;
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();
    await preferences.setString(_languageKey, newLocale.languageCode);
  }

  String translate(final String key) => _values[key] ?? key;
}

extension BuildContextTranslate on BuildContext {
  String translate(final String key) =>
      AppTranslations.maybeOf(this)?.translate(key) ?? key;
}

class _AppTranslationsDelegate extends LocalizationsDelegate<AppTranslations> {
  const _AppTranslationsDelegate();

  @override
  bool isSupported(final Locale locale) => AppTranslations.supportedLocales
      .any((final Locale supported) => supported.languageCode == locale.languageCode);

  @override
  Future<AppTranslations> load(final Locale locale) async {
    final String languageCode = isSupported(locale) ? locale.languageCode : 'es';
    final String content = await rootBundle.loadString(
      'assets/translations/$languageCode.json',
    );
    final Map<String, dynamic> data = jsonDecode(content) as Map<String, dynamic>;
    final Map<String, String> values = data.map<String, String>(
      (final String key, final dynamic value) =>
          MapEntry<String, String>(key, value.toString()),
    );
    return AppTranslations(values);
  }

  @override
  bool shouldReload(final LocalizationsDelegate<AppTranslations> old) => false;
}

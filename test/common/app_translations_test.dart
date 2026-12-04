import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_portal/common/translation/app_translations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('carga las traducciones en español', () async {
    final AppTranslations translations =
        await AppTranslations.delegate.load(const Locale('es'));

    expect(translations.translate('app.title'), 'Portal de Solicitudes');
  });

  test('carga las traducciones en inglés', () async {
    final AppTranslations translations =
        await AppTranslations.delegate.load(const Locale('en'));

    expect(translations.translate('app.title'), 'Request Portal');
  });

  test('devuelve la clave cuando no existe la traducción', () async {
    final AppTranslations translations =
        await AppTranslations.delegate.load(const Locale('es'));

    expect(translations.translate('clave.inexistente'), 'clave.inexistente');
  });

  test('es.json y en.json tienen las mismas claves', () async {
    final Map<String, dynamic> spanish = await _loadJson('es');
    final Map<String, dynamic> english = await _loadJson('en');

    expect(spanish.keys.toSet(), english.keys.toSet());
  });

  test('guarda y restaura el idioma elegido', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppTranslations.locale.value = AppTranslations.supportedLocales.first;

    await AppTranslations.setLocale(const Locale('en'));
    AppTranslations.locale.value = AppTranslations.supportedLocales.first;
    await AppTranslations.loadSavedLocale();

    expect(AppTranslations.locale.value.languageCode, 'en');
  });
}

Future<Map<String, dynamic>> _loadJson(final String languageCode) async {
  final String content = await rootBundle.loadString(
    'assets/translations/$languageCode.json',
  );
  return jsonDecode(content) as Map<String, dynamic>;
}

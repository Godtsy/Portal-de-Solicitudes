import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_portal/common/translation/app_translations.dart';
import 'package:request_portal/home/home_page.dart';

void main() {
  testWidgets('muestra el saludo y el título de la app', (
    final WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: AppTranslations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          _TestTranslationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const HomePage(),
      ),
    );

    expect(find.text('Hola'), findsOneWidget);
    expect(find.text('Portal de Solicitudes'), findsOneWidget);
  });
}

class _TestTranslationsDelegate extends LocalizationsDelegate<AppTranslations> {
  const _TestTranslationsDelegate();

  @override
  bool isSupported(final Locale locale) => true;

  @override
  Future<AppTranslations> load(final Locale locale) {
    return SynchronousFuture<AppTranslations>(
      const AppTranslations(<String, String>{
        'app.title': 'Portal de Solicitudes',
        'home.greeting': 'Hola',
      }),
    );
  }

  @override
  bool shouldReload(final LocalizationsDelegate<AppTranslations> old) => false;
}

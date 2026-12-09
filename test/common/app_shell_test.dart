import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:request_portal/common/shell/app_shell.dart';
import 'package:request_portal/common/translation/app_translations.dart';
import 'package:request_portal/routes/route_constants.dart';

void main() {
  Widget buildShell(final double width) {
    return MaterialApp(
      locale: const Locale('es'),
      supportedLocales: AppTranslations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        _TestTranslationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          height: 800,
          child: const AppShell(
            location: RouteConstants.home,
            child: SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  testWidgets('en ancho muestra el menú lateral y los selectores', (
    final WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildShell(1000));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Solicitudes'), findsOneWidget);
    expect(find.byIcon(Icons.translate), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('en móvil estrecho usa el drawer sin desbordarse', (
    final WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildShell(360));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Solicitudes'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
        'nav.home': 'Inicio',
        'nav.requests': 'Solicitudes',
        'common.language': 'Idioma',
        'common.theme': 'Tema',
      }),
    );
  }

  @override
  bool shouldReload(final LocalizationsDelegate<AppTranslations> old) => false;
}

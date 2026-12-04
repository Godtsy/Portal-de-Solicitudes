import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'common/theme/app_theme.dart';
import 'common/theme/theme_notifier.dart';
import 'common/translation/app_translations.dart';
import 'routes/app_router.dart';

class RequestPortal extends StatelessWidget {
  const RequestPortal({super.key});

  @override
  Widget build(final BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeNotifier.shared,
      builder: (
        final BuildContext context,
        final ThemeMode themeMode,
        final Widget? child,
      ) {
        return ValueListenableBuilder<Locale>(
          valueListenable: AppTranslations.locale,
          builder: (
            final BuildContext context,
            final Locale locale,
            final Widget? child,
          ) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: appRouter,
              onGenerateTitle: (final BuildContext context) =>
                  context.translate('app.title'),
              theme: AppTheme.theme(context),
              darkTheme: AppTheme.darkTheme(context),
              themeMode: themeMode,
              locale: locale,
              supportedLocales: AppTranslations.supportedLocales,
              localizationsDelegates:
                  const <LocalizationsDelegate<dynamic>>[
                AppTranslations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
            );
          },
        );
      },
    );
  }
}

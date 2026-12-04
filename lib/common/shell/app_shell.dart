import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routes/route_constants.dart';
import '../theme/theme_notifier.dart';
import '../translation/app_translations.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  static const double _wideBreakpoint = 720;

  int get _selectedIndex =>
      location.startsWith(RouteConstants.requests) ? 1 : 0;

  void _onDestinationSelected(final BuildContext context, final int index) {
    context.go(index == 0 ? RouteConstants.home : RouteConstants.requests);
  }

  void _changeLanguage(final Locale locale) {
    AppTranslations.setLocale(locale);
  }

  void _toggleTheme(final BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    ThemeNotifier.shared.setMode(
      isDark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  @override
  Widget build(final BuildContext context) {
    return LayoutBuilder(
      builder: (final BuildContext context, final BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth >= _wideBreakpoint;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              context.translate('app.title'),
              overflow: TextOverflow.ellipsis,
            ),
            actions: <Widget>[
              PopupMenuButton<Locale>(
                tooltip: context.translate('common.language'),
                onSelected: _changeLanguage,
                icon: const Icon(Icons.translate),
                itemBuilder: (final BuildContext context) =>
                    <PopupMenuEntry<Locale>>[
                  const PopupMenuItem<Locale>(
                    value: Locale('es'),
                    child: Text('ES'),
                  ),
                  const PopupMenuItem<Locale>(
                    value: Locale('en'),
                    child: Text('EN'),
                  ),
                ],
              ),
              IconButton(
                tooltip: context.translate('common.theme'),
                onPressed: () => _toggleTheme(context),
                icon: Icon(
                  Theme.of(context).brightness == Brightness.dark
                      ? Icons.light_mode
                      : Icons.dark_mode,
                ),
              ),
            ],
          ),
          drawer: isWide ? null : _buildDrawer(context),
          body: isWide
              ? Row(
                  children: <Widget>[
                    _buildRail(context),
                    const VerticalDivider(width: 1),
                    Expanded(child: child),
                  ],
                )
              : child,
        );
      },
    );
  }

  Widget _buildRail(final BuildContext context) {
    return NavigationRail(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (final int index) =>
          _onDestinationSelected(context, index),
      labelType: NavigationRailLabelType.all,
      destinations: <NavigationRailDestination>[
        NavigationRailDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home),
          label: Text(context.translate('nav.home')),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.list_alt_outlined),
          selectedIcon: const Icon(Icons.list_alt),
          label: Text(context.translate('nav.requests')),
        ),
      ],
    );
  }

  Widget _buildDrawer(final BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: Text(context.translate('nav.home')),
              selected: _selectedIndex == 0,
              onTap: () {
                Navigator.of(context).pop();
                _onDestinationSelected(context, 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.list_alt_outlined),
              title: Text(context.translate('nav.requests')),
              selected: _selectedIndex == 1,
              onTap: () {
                Navigator.of(context).pop();
                _onDestinationSelected(context, 1);
              },
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../common/shell/app_shell.dart';
import '../common/translation/app_translations.dart';
import '../home/home_page.dart';
import 'route_constants.dart';

part 'app_router_requests.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: RouteConstants.home,
  routes: <RouteBase>[
    ShellRoute(
      builder: (
        final BuildContext context,
        final GoRouterState state,
        final Widget child,
      ) {
        return AppShell(
          location: state.uri.path,
          child: child,
        );
      },
      routes: <RouteBase>[
        GoRoute(
          path: RouteConstants.home,
          builder: (final BuildContext context, final GoRouterState state) =>
              const HomePage(),
        ),
        ...requestRoutes,
      ],
    ),
  ],
);

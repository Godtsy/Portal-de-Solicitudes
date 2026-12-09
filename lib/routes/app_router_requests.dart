part of 'app_router.dart';

final List<RouteBase> requestRoutes = <RouteBase>[
  GoRoute(
    path: RouteConstants.requests,
    builder: (final BuildContext context, final GoRouterState state) =>
        const _RequestsPlaceholderPage(),
  ),
];

class _RequestsPlaceholderPage extends StatelessWidget {
  const _RequestsPlaceholderPage();

  @override
  Widget build(final BuildContext context) {
    return Center(
      child: Text(
        context.translate('nav.requests'),
        style: Theme.of(context).textTheme.headlineSmall,
        textAlign: TextAlign.center,
      ),
    );
  }
}

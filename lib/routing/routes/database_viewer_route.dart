part of 'route.dart';

class DatabaseViewerRoute extends AppRoute {
  const DatabaseViewerRoute() : super('/database-viewer', name: 'database-viewer');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) {
    return buildPageWithAnimation(
      context: context,
      state: state,
      child: const DatabaseViewerScreen(),
    );
  }
}

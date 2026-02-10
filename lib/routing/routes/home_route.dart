part of 'route.dart';

class HomeRoute extends AppRoute {
  const HomeRoute() : super('/', name: 'Home');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) {
    final extra = state.extra as Map<String, dynamic>?;
    final showPopup = extra?['showCreateAgentPopup'] ?? false;

    return buildPageWithAnimation(
      context: context,
      state: state,
      child: NewHomeScreen(showCreateAgentPopup: showPopup),
    );
  }

  @override
  String route() => path;
}

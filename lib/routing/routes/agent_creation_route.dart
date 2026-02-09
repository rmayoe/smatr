part of 'route.dart';

class AgentCreationRoute extends AppRoute {
  const AgentCreationRoute() : super('/agent-creation', name: 'AgentCreation');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) => buildPageWithAnimation(
    context: context,
    state: state,
    child: const AgentCreationFlow(),
    slideFrom: SlideDirection.bottom,
  );

  @override
  String route() => path;
}

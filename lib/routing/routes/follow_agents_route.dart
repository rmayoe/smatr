part of 'route.dart';

class FollowAgentsRoute extends AppRoute {
  const FollowAgentsRoute() : super('/follow_agents', name: 'FollowAgents');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) =>
      buildPageWithAnimation(context: context, state: state, child: const FollowAgentsScreen());

  @override
  String route() => path;
}

part of 'route.dart';

class AgentDetailRoute extends AppRoute {
  const AgentDetailRoute() : super('/agent/:id', name: 'AgentDetail');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) => buildPageWithAnimation(
    context: context,
    state: state,
    child: AgentDetailScreen(agentId: state.pathParameters['id']),
  );

  @override
  String route({String? id}) => '/agent/${id ?? ''}';
}

part of 'route.dart';

class PlanDetailRoute extends AppRoute {
  const PlanDetailRoute() : super('/plan/:id', name: 'PlanDetail');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) => buildPageWithAnimation(
    context: context,
    state: state,
    child: AgentDetailScreen(agentId: state.pathParameters['id']),
  );

  @override
  String route({String? id}) => '/plan/${id ?? ''}';
}

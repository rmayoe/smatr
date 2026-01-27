part of 'route.dart';

class PractaeContentRoute extends AppRoute {
  const PractaeContentRoute() : super('/practae/:id', name: 'PractaeContent');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) => buildPageWithAnimation(
    context: context,
    state: state,
    child: PractaeContentScreen(practaeId: state.pathParameters['id']!),
  );

  @override
  String route({String? id}) => '/practae/${id ?? ''}';
}

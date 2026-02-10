part of 'route.dart';

class DemoRoute extends AppRoute {
  const DemoRoute() : super('/demo', name: 'Demo');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) =>
      buildPageWithAnimation(context: context, state: state, child: const DemoLogoScreen());

  @override
  String route() => path;
}

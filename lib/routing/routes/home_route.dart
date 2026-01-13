part of 'route.dart';

class HomeRoute extends AppRoute {
  const HomeRoute()
      : super(
          '/',
          name: 'Home',
        );

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) =>
      buildPageWithAnimation(
        context: context,
        state: state,
        child: const HomeScreen(),
      );

  @override
  String route() => path;
}

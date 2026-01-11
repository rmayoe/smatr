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
        child: const _PlaceholderHomeScreen(),
      );

  @override
  String route() => path;
}

// Placeholder home screen - replace with actual home screen
class _PlaceholderHomeScreen extends StatelessWidget {
  const _PlaceholderHomeScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Home Screen')),
    );
  }
}

part of 'route.dart';

class OnboardingRoute extends AppRoute {
  const OnboardingRoute()
      : super(
          '/onboarding',
          name: 'Onboarding',
        );

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) =>
      buildPageWithAnimation(
        context: context,
        state: state,
        child: const OnboardingScreen(),
      );

  @override
  String route() => path;
}

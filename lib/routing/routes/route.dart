import 'package:practae/app/app_page_transition.dart';
import 'package:practae/features/auth/screens/sign_in_screen.dart';
import 'package:practae/features/auth/screens/sign_up_screen.dart';
import 'package:practae/features/onboarding/screens/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Base class for all app routes
abstract class AppRoute {
  /// Path of the route (supports dynamic segments like ':id')
  final String path;

  /// Route name (Optional)
  final String? name;

  const AppRoute(this.path, {this.name});

  /// Override this to provide a page builder
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state);

  /// Converts the current route to a GoRoute
  GoRoute toGoRoute({List<GoRoute> children = const []}) {
    return GoRoute(
      path: path,
      name: name,
      pageBuilder: pageBuilder,
      routes: children,
    );
  }

  /// Helper to get the route path
  String route() => path;

  // Route getters
  static OnboardingRoute get onboarding => const OnboardingRoute();
  static SignInRoute get signIn => const SignInRoute();
  static SignUpRoute get signUp => const SignUpRoute();
  static HomeRoute get home => const HomeRoute();
}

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

class SignInRoute extends AppRoute {
  const SignInRoute()
      : super(
          '/sign_in',
          name: 'SignIn',
        );

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) =>
      buildPageWithAnimation(
        context: context,
        state: state,
        child: const SignIn(),
      );

  @override
  String route() => '/sign_in';
}

class SignUpRoute extends AppRoute {
  const SignUpRoute()
      : super(
          '/sign_up',
          name: 'SignUp',
        );

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) =>
      buildPageWithAnimation(
        context: context,
        state: state,
        child: const SignUp(),
      );

  @override
  String route() => '/sign_up';
}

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

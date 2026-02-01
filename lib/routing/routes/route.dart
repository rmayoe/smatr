import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/app/app_page_transition.dart';
import 'package:practae/features/auth/screens/sign_in_screen.dart';
import 'package:practae/features/auth/screens/sign_up_screen.dart';
import 'package:practae/features/chat/screens/chat_screen.dart';
import 'package:practae/features/debug/screens/database_viewer_screen.dart';
import 'package:practae/features/demo/demo_bottom_bar.dart';
import 'package:practae/features/home/screens/new_home_screen.dart';
import 'package:practae/features/onboarding/screens/onboarding_screen.dart';
import 'package:practae/features/plan/screens/plan_detail_screen.dart';
import 'package:practae/features/practae/screens/practae_content_screen.dart';

part 'chat_route.dart';
part 'database_viewer_route.dart';
part 'demo_route.dart';
part 'home_route.dart';
part 'onboarding_route.dart';
part 'plan_detail_route.dart';
part 'practae_content_route.dart';
part 'sign_in_route.dart';
part 'sign_up_route.dart';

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
    return GoRoute(path: path, name: name, pageBuilder: pageBuilder, routes: children);
  }

  /// Helper to get the route path
  String route() => path;

  // Route getters
  static OnboardingRoute get onboarding => const OnboardingRoute();
  static SignInRoute get signIn => const SignInRoute();
  static SignUpRoute get signUp => const SignUpRoute();
  static HomeRoute get home => const HomeRoute();
  static ChatRoute get chat => const ChatRoute();
  static PlanDetailRoute get planDetail => const PlanDetailRoute();
  static PractaeContentRoute get practaeContent => const PractaeContentRoute();
  static DemoRoute get demoRoute => DemoRoute();
  static DatabaseViewerRoute get databaseViewer => const DatabaseViewerRoute();
}

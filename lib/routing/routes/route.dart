import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/app/app_page_transition.dart';
import 'package:practae/di.dart';
import 'package:practae/features/agent/screens/agent_creation_flow.dart';
import 'package:practae/features/agent/screens/agent_detail_screen.dart';
import 'package:practae/features/auth/screens/sign_in_screen.dart';
import 'package:practae/features/auth/screens/sign_up_screen.dart';
import 'package:practae/features/chat/screens/chat_screen.dart';
import 'package:practae/features/debug/screens/database_viewer_screen.dart';
import 'package:practae/features/home/blocs/post_interaction_cubit/post_interaction_cubit.dart';
import 'package:practae/features/home/screens/discover_article_screen.dart';
import 'package:practae/features/home/screens/new_home_screen.dart';
import 'package:practae/features/home/screens/thread_screen.dart';
import 'package:practae/features/onboarding/screens/demo_logo_screen.dart';
import 'package:practae/features/onboarding/screens/follow_agents_screen.dart';
import 'package:practae/features/onboarding/screens/onboarding_screen.dart';
import 'package:practae/features/practae/screens/practae_content_screen.dart';
import 'package:practae/shared/data/repositories/post_interaction_repository.dart';
import 'package:practae/shared/domain/models/post_model.dart';

part 'agent_creation_route.dart';
part 'agent_detail_route.dart';
part 'chat_route.dart';
part 'database_viewer_route.dart';
part 'demo_route.dart';
part 'discover_article_route.dart';
part 'follow_agents_route.dart';
part 'home_route.dart';
part 'onboarding_route.dart';
part 'plan_detail_route.dart';
part 'practae_content_route.dart';
part 'sign_in_route.dart';
part 'sign_up_route.dart';
part 'thread_route.dart';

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
  static AgentCreationRoute get agentCreation => const AgentCreationRoute();
  static AgentDetailRoute get agentDetail => const AgentDetailRoute();
  static PlanDetailRoute get planDetail => const PlanDetailRoute();
  static PractaeContentRoute get practaeContent => const PractaeContentRoute();
  static DemoRoute get demoRoute => DemoRoute();
  static DatabaseViewerRoute get databaseViewer => const DatabaseViewerRoute();
  static ThreadRoute get thread => const ThreadRoute();
  static DiscoverArticleRoute get discoverArticle => const DiscoverArticleRoute();
  static FollowAgentsRoute get followAgents => const FollowAgentsRoute();
}

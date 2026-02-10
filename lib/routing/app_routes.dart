import 'package:go_router/go_router.dart';
import 'package:practae/di.dart';
import 'package:practae/routing/interceptor/auth_interceptor.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/routing/redirect_handler.dart';
import 'package:practae/shared/routing/router_refresh_stream.dart';

class AppRoutes {
  final isDemo = false;
  final AuthService _authService = gi<AuthService>();

  late final GoRouter router = GoRouter(
    refreshListenable: RouterRefreshStream(_authService.onAuthUserChanges),
    initialLocation: _resolveInitialRoute(),
    redirect: RedirectHandler(interceptors: [AuthInterceptor()]).call,
    routes: [
      AppRoute.onboarding.toGoRoute(),
      AppRoute.signIn.toGoRoute(),
      AppRoute.signUp.toGoRoute(),
      AppRoute.followAgents.toGoRoute(),
      AppRoute.home.toGoRoute(),
      AppRoute.chat.toGoRoute(),
      AppRoute.agentCreation.toGoRoute(),
      AppRoute.planDetail.toGoRoute(),
      AppRoute.practaeContent.toGoRoute(),
      AppRoute.thread.toGoRoute(),
      AppRoute.discoverArticle.toGoRoute(),
      AppRoute.databaseViewer.toGoRoute(),
      AppRoute.demoRoute.toGoRoute(),
    ],
  );

  String _resolveInitialRoute() {
    if (isDemo) {
      return AppRoute.demoRoute.route();
    }

    final isAuthenticated = _authService.auth.currentUser != null;
    return isAuthenticated ? AppRoute.home.route() : AppRoute.onboarding.route();
  }
}

import 'package:practae/di.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/routing/route_interceptor.dart';
import 'package:flutter/material.dart';

class AuthInterceptor extends RouteInterceptor {
  AuthInterceptor();

  @override
  Uri? call(BuildContext context, Uri uri) {
    final isAuthenticated = gi<AuthService>().auth.currentUser != null;

    final unautheticatedRoutes = [
      AppRoute.onboarding.route(),
      AppRoute.signIn.route(),
      AppRoute.signUp.route(),
    ];
    final containsUnauthenticatedRoute = unautheticatedRoutes.contains(uri.path);

    // Redirect unauthenticated users to the login page
    if (!isAuthenticated && !containsUnauthenticatedRoute) {
      return Uri.parse(AppRoute.onboarding.route());
    }

    // Redirect authenticated users away from the login page
    if (isAuthenticated && containsUnauthenticatedRoute) {
      return Uri.parse(AppRoute.home.route());
    }

    // No redirection needed
    return null;
  }
}

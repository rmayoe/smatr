import 'package:practae/shared/routing/route_interceptor.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RedirectHandler {
  const RedirectHandler({
    this.interceptors = const [],
  });

  final List<RouteInterceptor> interceptors;

  String? call(BuildContext context, GoRouterState state) {
    final initialUri = state.uri;
    Uri uri = initialUri;

    for (final interceptor in interceptors) {
      uri = interceptor(context, uri) ?? uri;
    }

    if (uri != initialUri) {
      debugPrint('Redirecting to $uri');
      return uri.toString();
    }
    return null;
  }
}

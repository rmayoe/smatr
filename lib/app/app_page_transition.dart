import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum SlideDirection { right, bottom, left, top }

CustomTransitionPage<T> buildPageWithAnimation<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
  SlideDirection slideFrom = SlideDirection.right,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final begin = switch (slideFrom) {
        SlideDirection.right => const Offset(1.0, 0.0),
        SlideDirection.bottom => const Offset(0.0, 1.0),
        SlideDirection.left => const Offset(-1.0, 0.0),
        SlideDirection.top => const Offset(0.0, -1.0),
      };
      const end = Offset.zero;
      const curve = Curves.easeInOut;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}

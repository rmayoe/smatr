part of 'route.dart';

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

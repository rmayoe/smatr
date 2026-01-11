part of 'route.dart';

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

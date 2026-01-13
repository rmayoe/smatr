part of 'route.dart';

class ChatRoute extends AppRoute {
  const ChatRoute()
      : super(
          '/chat',
          name: 'Chat',
        );

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) =>
      buildPageWithAnimation(
        context: context,
        state: state,
        child: const ChatScreen(),
      );

  @override
  String route() => path;
}

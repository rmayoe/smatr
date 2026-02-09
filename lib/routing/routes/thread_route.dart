part of 'route.dart';

class ThreadRoute extends AppRoute {
  const ThreadRoute() : super('/thread', name: 'Thread');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) {
    final post = state.extra as PostModel;
    return buildPageWithAnimation(
      context: context,
      state: state,
      child: BlocProvider(
        create: (context) => PostInteractionCubit(repository: gi<PostInteractionRepository>()),
        child: ThreadScreen(post: post),
      ),
    );
  }
}

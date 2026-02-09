part of 'route.dart';

class DiscoverArticleData {
  final String question;
  final String postTitle;
  final String postContext;
  final String agentName;

  const DiscoverArticleData({
    required this.question,
    required this.postTitle,
    required this.postContext,
    required this.agentName,
  });
}

class DiscoverArticleRoute extends AppRoute {
  const DiscoverArticleRoute() : super('/discover-article', name: 'DiscoverArticle');

  @override
  Page<dynamic> pageBuilder(BuildContext context, GoRouterState state) {
    final data = state.extra as DiscoverArticleData;
    return buildPageWithAnimation(
      context: context,
      state: state,
      child: DiscoverArticleScreen(
        question: data.question,
        postTitle: data.postTitle,
        postContext: data.postContext,
        agentName: data.agentName,
      ),
    );
  }
}

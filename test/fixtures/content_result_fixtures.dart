import 'package:practae/shared/ai/models/practae_content_result.dart';
import 'package:practae/shared/domain/models/content_data.dart';

/// Test fixtures for creating PractaeContentResult instances
class ContentResultFixtures {
  ContentResultFixtures._();

  /// Creates a basic PractaeContentResult with sensible defaults
  static PractaeContentResult create({
    String roadmapId = 'roadmap-1',
    String title = 'Test Content Title',
    String toLearn = 'What you will learn',
    Duration duration = const Duration(minutes: 15),
    ContentData? content,
  }) {
    return PractaeContentResult(
      roadmapId: roadmapId,
      title: title,
      toLearn: toLearn,
      duration: duration,
      content: content ?? createArticleContent(),
    );
  }

  /// Creates article content data
  static ArticleContentData createArticleContent({
    String id = 'article-1',
    String title = 'Article Title',
    String body = 'This is the article body content.',
  }) {
    return ArticleContentData(id: id, title: title, body: body);
  }
}

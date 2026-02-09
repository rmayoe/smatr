import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/domain/models/practae_model.dart';

/// Test fixtures for creating PractaeModel instances
class PractaeFixtures {
  PractaeFixtures._();

  /// Creates a basic PractaeModel with sensible defaults
  static PractaeModel create({
    String id = 'practae-1',
    String agentTitle = 'Test Agent',
    String title = 'Test Practae',
    String toLearn = 'Learn something useful',
    ContentData? content,
    Duration duration = const Duration(minutes: 15),
    DateTime? date,
    PractaeProgress progress = PractaeProgress.notStarted,
    String? agentId = 'agent-1',
  }) {
    return PractaeModel(
      id: id,
      agentTitle: agentTitle,
      title: title,
      toLearn: toLearn,
      content: content ?? createArticleContent(),
      duration: duration,
      date: date ?? DateTime.now(),
      progress: progress,
      agentId: agentId,
    );
  }

  /// Creates a completed practae
  static PractaeModel createCompleted({
    String id = 'practae-completed',
    String? agentId = 'agent-1',
  }) {
    return create(id: id, progress: PractaeProgress.completed, agentId: agentId);
  }

  /// Creates an in-progress practae
  static PractaeModel createInProgress({
    String id = 'practae-in-progress',
    String? agentId = 'agent-1',
  }) {
    return create(id: id, progress: PractaeProgress.inProgress, agentId: agentId);
  }

  /// Creates a practae scheduled for a specific date
  static PractaeModel createForDate(
    DateTime date, {
    String id = 'practae-dated',
    PractaeProgress progress = PractaeProgress.notStarted,
  }) {
    return create(id: id, date: date, progress: progress);
  }

  /// Creates article content data
  static ArticleContentData createArticleContent({
    String id = 'content-1',
    String title = 'Article Title',
    String body = 'Article body content goes here.',
  }) {
    return ArticleContentData(id: id, title: title, body: body);
  }
}

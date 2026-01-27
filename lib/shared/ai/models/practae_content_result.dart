import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/domain/models/section_model.dart';
import 'package:uuid/uuid.dart';

/// Result model for AI-generated practae content
class PractaeContentResult {
  final String roadmapId;
  final String title;
  final String toLearn;
  final Duration duration;
  final ContentData content;

  const PractaeContentResult({
    required this.roadmapId,
    required this.title,
    required this.toLearn,
    required this.duration,
    required this.content,
  });

  /// Parse the function response from AI into a PractaeContentResult
  factory PractaeContentResult.fromFunctionResponse(Map<String, dynamic> data) {
    final contentType = data['contentType'] as String;
    final ContentData content;

    if (contentType == 'article') {
      content = ArticleContentData(
        id: const Uuid().v4(),
        title: data['articleTitle'] as String? ?? '',
        body: data['articleBody'] as String? ?? '',
      );
    } else {
      // Section content
      final sectionsData = data['sections'] as List<dynamic>? ?? [];
      final sections = sectionsData.map((s) {
        final sectionMap = s as Map<String, dynamic>;
        return SectionModel(
          id: sectionMap['id'] as String? ?? const Uuid().v4(),
          title: sectionMap['title'] as String? ?? '',
          description: sectionMap['description'] as String? ?? '',
          content: sectionMap['content'] as String? ?? '',
        );
      }).toList();

      content = SectionContentData(id: const Uuid().v4(), sections: sections);
    }

    return PractaeContentResult(
      roadmapId: data['roadmapId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      toLearn: data['toLearn'] as String? ?? '',
      duration: Duration(minutes: (data['durationMinutes'] as int?) ?? 15),
      content: content,
    );
  }
}

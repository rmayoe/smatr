import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/di.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/domain/models/roadmap_model.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';
import 'package:uuid/uuid.dart';

class UpdateRoadmapFunction extends BaseFunctionCall {
  UpdateRoadmapFunction() : super('update_roadmap');

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Update the learning plan with a structured roadmap containing sections and topics',
      parameters: {
        'summary': Schema.string(description: 'Brief summary of the learning plan'),
        'sections': Schema.array(
          description: 'Learning sections/modules',
          items: Schema.object(
            properties: {
              'title': Schema.string(description: 'Section title'),
              'description': Schema.string(description: 'Section description'),
              'topics': Schema.array(
                description: 'Topics within this section',
                items: Schema.object(
                  properties: {
                    'title': Schema.string(description: 'Topic title'),
                    'description': Schema.string(description: 'Topic description'),
                  },
                ),
              ),
            },
          ),
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    final draftService = gi<DraftPlanService>();
    final draft = draftService.draft;

    if (draft == null) {
      return {'success': false, 'error': 'No draft plan found'};
    }

    final uuid = const Uuid();
    final summary = args['summary'] as String? ?? '';
    final sectionsData = args['sections'] as List? ?? [];

    // Parse sections
    final sections = sectionsData.map((sectionData) {
      final topicsData = (sectionData['topics'] as List?) ?? [];
      final topics = topicsData.map((topicData) {
        return RoadmapModel(
          id: uuid.v4(),
          title: (topicData['title'] as String?) ?? 'Untitled Topic',
          desc: (topicData['description'] as String?) ?? '',
        );
      }).toList();

      return SectionRoadmapModel(
        id: uuid.v4(),
        title: (sectionData['title'] as String?) ?? 'Untitled Section',
        desc: (sectionData['description'] as String?) ?? '',
        roadmaps: topics,
      );
    }).toList();

    // Update draft with roadmap and summary
    final updatedSummary = draft.summary.copyWith(summary: summary);
    final updatedDraft = draft.copyWith(summary: updatedSummary, roadmap: sections);

    draftService.updateDraft(updatedDraft);

    return {'success': true, 'sectionsCount': sections.length};
  }
}

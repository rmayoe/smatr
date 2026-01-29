import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/di.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/domain/models/roadmap_model.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';
import 'package:uuid/uuid.dart';

/// Function for editing a specific section of the roadmap by index.
/// More efficient than update_roadmap for single section edits.
class EditRoadmapSectionFunction extends BaseFunctionCall {
  EditRoadmapSectionFunction() : super('edit_roadmap_section');

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Edit a specific section of the roadmap by index. Use this instead of update_roadmap when user wants to modify a particular section. Only returns the changed section for efficiency.',
      parameters: {
        'sectionIndex': Schema.integer(description: 'Zero-based index of the section to edit'),
        'section': Schema.object(
          description: 'The updated section data',
          properties: {
            'title': Schema.string(description: 'Section title'),
            'description': Schema.string(description: 'Section description'),
            'topics': Schema.array(
              description: 'Topics/units within this section',
              items: Schema.object(
                properties: {
                  'title': Schema.string(description: 'Topic title'),
                  'description': Schema.string(description: 'Topic description'),
                },
              ),
            ),
          },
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

    final sectionIndex = args['sectionIndex'] as int?;
    final sectionData = args['section'] as Map<String, dynamic>?;

    if (sectionIndex == null || sectionData == null) {
      return {'success': false, 'error': 'Missing sectionIndex or section data'};
    }

    if (sectionIndex < 0 || sectionIndex >= draft.roadmap.length) {
      return {
        'success': false,
        'error': 'Section index $sectionIndex out of bounds (0-${draft.roadmap.length - 1})',
      };
    }

    final uuid = const Uuid();
    final existingSection = draft.roadmap[sectionIndex];

    // Parse topics from section data
    final topicsData = (sectionData['topics'] as List?) ?? [];
    final topics = topicsData.map((topicData) {
      return RoadmapModel(
        id: uuid.v4(),
        title: (topicData['title'] as String?) ?? 'Untitled Topic',
        desc: (topicData['description'] as String?) ?? '',
      );
    }).toList();

    // Create updated section, preserving ID
    final updatedSection = SectionRoadmapModel(
      id: existingSection.id,
      title: (sectionData['title'] as String?) ?? existingSection.title,
      desc: (sectionData['description'] as String?) ?? existingSection.desc,
      roadmaps: topics.isNotEmpty ? topics : existingSection.roadmaps,
    );

    // Update only this section in draft
    draftService.updateRoadmapSection(sectionIndex, updatedSection);

    return {
      'success': true,
      'sectionIndex': sectionIndex,
      'sectionTitle': updatedSection.title,
      'topicsCount': updatedSection.roadmaps.length,
    };
  }
}

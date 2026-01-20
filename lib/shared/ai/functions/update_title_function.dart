import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/di.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/display_time_model.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';
import 'package:uuid/uuid.dart';

/// Updates the learning plan title based on user's goal.
/// This is a DATA function - returns data to AI (isClientSide: false).
class UpdateTitleFunction extends BaseFunctionCall {
  UpdateTitleFunction() : super('update_title', isClientSide: false);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Update the learning plan title based on user\'s goal',
      parameters: {'title': Schema.string(description: 'The title of the learning plan')},
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    final draftService = gi<DraftPlanService>();
    final title = args['title'] as String;
    final uuid = const Uuid();

    // Create or update draft plan with title
    final draft =
        draftService.draft?.copyWith(title: title) ??
        LearnPlanModel(
          id: uuid.v4(),
          title: title,
          chats: [],
          summary: const AISummaryModel(summary: '', important: ''),
          displayTime: DisplayTimeModel(startDateTime: DateTime.now()),
          viewSummary: '',
          roadmap: [],
          streakCount: 0,
        );

    draftService.updateDraft(draft);

    return {'success': true, 'title': title};
  }
}

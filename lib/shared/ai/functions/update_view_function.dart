import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/di.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';

class UpdateViewFunction extends BaseFunctionCall {
  UpdateViewFunction() : super('update_view', isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Update the learning plan view preference',
      parameters: {
        'viewType': Schema.string(description: 'The type of view preference for the learning plan'),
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

    final viewType = args['viewType'] as String;

    // Store view type in summary for now (can be extended later)
    final updatedSummary = draft.summary.copyWith(important: 'View: $viewType');

    final updatedDraft = draft.copyWith(summary: updatedSummary);
    draftService.updateDraft(updatedDraft);

    return {'success': true, 'viewType': viewType};
  }
}

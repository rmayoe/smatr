import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/di.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/data/repositories/learn_plan_repository.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';
import 'package:practae/shared/services/practae_generation_service.dart';

/// Creates and saves the learning plan with AI-generated summary.
/// This is a DATA function - returns data to AI (isClientSide: false).
class CreatePlanFunction extends BaseFunctionCall {
  CreatePlanFunction() : super('create_learn_plan', isClientSide: false);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Finalize and create the learning plan with AI-generated summary',
      parameters: {
        'summary': Schema.string(
          description:
              'A brief summary of what this learning plan covers and what the user will achieve',
        ),
        'important': Schema.string(
          description: 'Key points or important notes about this learning plan',
        ),
        'viewSummary': Schema.string(
          description:
              'A short one-line summary for display in the plan list (e.g., "Learn Flutter basics in 30 days")',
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

    // Validate draft has required fields
    if (draft.title.isEmpty) {
      return {'success': false, 'error': 'Plan must have a title'};
    }

    final summary = args['summary'] as String? ?? '';
    final important = args['important'] as String? ?? '';
    final viewSummary = args['viewSummary'] as String? ?? draft.viewSummary;

    // Create final plan with AI-generated summary
    final finalPlan = draft.copyWith(
      summary: AISummaryModel(summary: summary, important: important),
      viewSummary: viewSummary,
    );

    // Save to repository
    try {
      final repository = gi<LearnPlanRepository>();
      await repository.create(finalPlan);

      // Generate the first practae for this plan
      final generationService = gi<PractaeGenerationService>();
      await generationService.ensurePlanHasUpcomingPractae(finalPlan.id);

      // Clear draft after successful save
      draftService.clear();

      return {
        'success': true,
        'planId': finalPlan.id,
        'plan': _planToJson(finalPlan),
        'message': 'Plan created successfully!',
      };
    } catch (e) {
      return {'success': false, 'error': 'Failed to save plan: $e'};
    }
  }

  Map<String, dynamic> _planToJson(LearnPlanModel plan) {
    return {
      'id': plan.id,
      'title': plan.title,
      'summary': plan.summary.summary,
      'important': plan.summary.important,
      'viewSummary': plan.viewSummary,
      'sectionsCount': plan.roadmap.length,
    };
  }
}

import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/di.dart';
import 'package:practae/features/agent/services/draft_agent_service.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/services/practae_generation_service.dart';

/// Creates and saves the agent with AI-generated summary.
/// This is a DATA function - returns data to AI (isClientSide: false).
class CreateAgentFunction extends BaseFunctionCall {
  CreateAgentFunction() : super('create_agent', isClientSide: false);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Finalize and create the agent with AI-generated summary',
      parameters: {
        'summary': Schema.string(
          description: 'A brief summary of what this agent covers and what the user will achieve',
        ),
        'important': Schema.string(description: 'Key points or important notes about this agent'),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    final draftService = gi<DraftAgentService>();
    final draft = draftService.draft;

    if (draft == null) {
      return {'success': false, 'error': 'No draft agent found'};
    }

    // Validate draft has required fields
    if (draft.title.isEmpty) {
      return {'success': false, 'error': 'Agent must have a title'};
    }

    final summary = args['summary'] as String? ?? '';
    final important = args['important'] as String? ?? '';

    // Create final agent with AI-generated summary
    final finalAgent = draft.copyWith(
      summary: AISummaryModel(summary: summary, important: important),
    );

    // Save to repository
    try {
      final repository = gi<IAgentRepository>();
      await repository.create(finalAgent);

      // Generate the first practae for this agent
      final generationService = gi<PractaeGenerationService>();
      await generationService.ensureAgentHasUpcomingPractae(finalAgent.id);

      // Clear draft after successful save
      draftService.clear();

      return {
        'success': true,
        'agentId': finalAgent.id,
        'agent': _agentToJson(finalAgent),
        'message': 'Agent created successfully!',
      };
    } catch (e) {
      return {'success': false, 'error': 'Failed to save agent: $e'};
    }
  }

  Map<String, dynamic> _agentToJson(AgentModel agent) {
    return {
      'id': agent.id,
      'title': agent.title,
      'agentName': agent.agentName,
      'summary': agent.summary.summary,
      'important': agent.summary.important,
      'preferredContent': agent.preferredContent,
    };
  }
}

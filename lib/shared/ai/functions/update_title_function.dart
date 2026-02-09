import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/di.dart';
import 'package:practae/features/agent/services/draft_agent_service.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:uuid/uuid.dart';

/// Updates the learning agent title based on user's goal.
/// This is a DATA function - returns data to AI (isClientSide: false).
class UpdateTitleFunction extends BaseFunctionCall {
  UpdateTitleFunction() : super('update_title', isClientSide: false);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Update the learning agent title and social media username based on user\'s goal',
      parameters: {
        'title': Schema.string(description: 'The title of the learning agent'),
        'agentName': Schema.string(
          description:
              'Interesting social media username for the agent (e.g., @CodeMaster, @HistoryBuff)',
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    final draftService = gi<DraftAgentService>();
    final title = args['title'] as String;
    final agentName = args['agentName'] as String? ?? '@${title.replaceAll(' ', '').toLowerCase()}';
    final uuid = const Uuid();

    // Create or update draft agent with title and agentName
    final draft =
        draftService.draft?.copyWith(title: title, agentName: agentName) ??
        AgentModel(
          id: uuid.v4(),
          title: title,
          agentName: agentName,
          summary: const AISummaryModel(summary: '', important: ''),
          preferredContent: [],
          personalization: null,
          isRetired: false,
        );

    draftService.updateDraft(draft);

    return {'success': true, 'title': title, 'agentName': agentName};
  }
}

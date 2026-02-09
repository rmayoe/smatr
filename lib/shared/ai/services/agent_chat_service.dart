import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/functions/create_agent_function.dart';
import 'package:practae/shared/ai/functions/preview_agent_function.dart';
import 'package:practae/shared/ai/functions/show_personalize_ui_function.dart';
import 'package:practae/shared/ai/functions/update_title_function.dart';

/// AI service for managing agent creation chat
/// Note: No schedule/frequency - agents generate content on-demand
class AgentChatService extends BaseGeminiService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [
    // Data functions (isClientSide: false) - return data to AI
    UpdateTitleFunction(),
    CreateAgentFunction(),

    // UI functions (isClientSide: true) - trigger client-side UI
    ShowPersonalizeUIFunction(),
    PreviewAgentFunction(),
  ];

  /// Initialize the agent chat service with system prompt
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/agent_chat_system.txt');

    await initialize(systemPromptText: systemPrompt, modelName: 'models/gemini-2.5-flash');
  }
}

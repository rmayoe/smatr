import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/functions/generate_agent_function.dart';

/// Service for AI-powered agent creation - extends BaseGeminiService
class AgentCreationService extends BaseGeminiService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [GenerateAgentFunction()];

  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/agent_chat_system2.txt');

    await initialize(
      systemPromptText: systemPrompt,
      modelName: 'models/gemini-2.5-flash',
      onlyFunctionCalls: true,
    );
  }

  /// Generate agent name, title, and ALL personalization questions upfront
  Future<void> generateAgentFromTopic(String topic) async {
    await sendMessage('Create an agent for: $topic');
  }
}

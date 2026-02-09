import 'dart:async';

import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/functions/generate_practae_content_function.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/ai/models/practae_content_result.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('PractaeContentService');

/// Interface for PractaeContentService to enable dependency injection and testing.
abstract class IPractaeContentService {
  /// Generate content for a practae based on agent configuration
  Future<PractaeContentResult> generateAgentContent({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  });
}

/// AI service for generating practae learning content
class PractaeContentService extends BaseGeminiService implements IPractaeContentService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [GeneratePractaeContentFunction()];

  /// Initialize the practae content service with system prompt
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/practae_content_system.txt');

    await initialize(
      systemPromptText: systemPrompt,
      onlyFunctionCalls: true, // Force function calls instead of text JSON
    );
  }

  @override
  /// Generate content for a practae based on agent configuration
  Future<PractaeContentResult> generateAgentContent({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  }) async {
    // Clear chat history to avoid any stale/corrupted state
    clearHistory();

    final prompt = _buildAgentGenerationPrompt(
      agentTitle: agentTitle,
      agentSummary: agentSummary,
      preferredContent: preferredContent,
      personalization: personalization,
    );

    _log.debug('generateAgentContent', 'Generating content for agent: $agentTitle');
    _log.debug('generateAgentContent', 'Prompt length: ${prompt.length}');

    // Validate prompt isn't empty
    if (prompt.trim().isEmpty) {
      throw StateError('Cannot generate content: prompt is empty');
    }

    // Create a completer to wait for the function call response
    final completer = Completer<PractaeContentResult>();

    // Listen for the response
    late StreamSubscription<GeminiResponse> subscription;
    subscription = responseStream.listen(
      (response) {
        _log.debug(
          'generateAgentContent',
          'Received response: ${response.text?.length ?? 0} chars, ${response.functionCalls.length} function calls',
        );
        if (response.functionCalls.isNotEmpty) {
          final functionCall = response.functionCalls.first;
          if (functionCall.name == 'generate_practae_content') {
            try {
              final result = PractaeContentResult.fromFunctionResponse(functionCall.args);
              if (!completer.isCompleted) {
                completer.complete(result);
              }
              subscription.cancel();
            } catch (e) {
              _log.error('generateAgentContent', 'Failed to parse function response: $e');
              if (!completer.isCompleted) {
                completer.completeError(e);
              }
              subscription.cancel();
            }
          }
        }
      },
      onError: (error) {
        _log.error('generateAgentContent', 'Stream error: $error');
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
    );

    // Send the message
    try {
      await sendMessage(prompt);
    } catch (e) {
      _log.error('generateAgentContent', 'Failed to send message: $e');
      subscription.cancel();
      rethrow;
    }

    // Wait for result with timeout
    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {
        subscription.cancel();
        throw TimeoutException('Content generation timed out');
      },
    );
  }

  /// Build the prompt for generating practae content from agent
  String _buildAgentGenerationPrompt({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  }) {
    final buffer = StringBuffer();

    buffer.writeln('## Learning Agent: $agentTitle');
    buffer.writeln();
    buffer.writeln('### Summary');
    buffer.writeln(agentSummary);
    buffer.writeln();
    buffer.writeln('### Preferred Content Format');
    buffer.writeln(preferredContent.join(', '));
    buffer.writeln();

    if (personalization != null && personalization.isNotEmpty) {
      buffer.writeln('### User Preferences');
      for (final pref in personalization) {
        buffer.writeln('- ${pref.question}: ${pref.selectedAnswers.join(", ")}');
      }
      buffer.writeln();
    }

    buffer.writeln('### Task');
    buffer.writeln(
      'Generate engaging learning content for this agent based on the topic and user preferences.',
    );
    buffer.writeln(
      'Create fresh, progressive content that helps the user learn about ${agentTitle}.',
    );

    return buffer.toString();
  }
}

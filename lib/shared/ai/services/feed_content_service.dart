import 'dart:async';

import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/functions/generate_feed_content_function.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/ai/models/feed_content_result.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/domain/models/suggested_question_model.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('FeedContentService');

/// Interface for FeedContentService to enable dependency injection and testing.
abstract class IFeedContentService {
  Future<void> init();
  Future<List<FeedContentResult>> generatePostContent({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    required List<SuggestedQuestionModel> questions,
    List<PersonalizeDataModel>? personalization,
  });
}

/// AI service for generating social feed post content
class FeedContentService extends BaseGeminiService implements IFeedContentService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [GenerateFeedContentFunction()];

  @override
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/feed_content_system.txt');
    await initialize(
      systemPromptText: systemPrompt,
      modelName: 'gemini-3-flash-preview',
      onlyFunctionCalls: true, // Force function calls instead of text JSON
    );
  }

  @override
  Future<List<FeedContentResult>> generatePostContent({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    required List<SuggestedQuestionModel> questions,
    List<PersonalizeDataModel>? personalization,
  }) async {
    // Clear chat history to avoid any stale/corrupted state
    clearHistory();

    final prompt = _buildPrompt(
      agentTitle: agentTitle,
      agentSummary: agentSummary,
      preferredContent: preferredContent,
      questions: questions,
      personalization: personalization,
    );

    _log.debug(
      'generatePostContent',
      'Generating ${questions.length} posts for agent: $agentTitle',
    );

    // Validate prompt isn't empty
    if (prompt.trim().isEmpty) {
      throw StateError('Cannot generate content: prompt is empty');
    }

    // Create a completer to wait for the function call response
    final completer = Completer<List<FeedContentResult>>();

    // Listen for the response
    late StreamSubscription<GeminiResponse> subscription;
    subscription = responseStream.listen(
      (response) {
        _log.debug(
          'generatePostContent',
          'Received response: ${response.functionCalls.length} function calls',
        );
        if (response.functionCalls.isNotEmpty) {
          final functionCall = response.functionCalls.first;
          if (functionCall.name == 'generate_feed_content') {
            try {
              final results = FeedContentResult.parseAllFromFunctionResponse(functionCall.args);
              if (!completer.isCompleted) {
                completer.complete(results);
              }
              subscription.cancel();
            } catch (e) {
              _log.error('generatePostContent', 'Failed to parse function response: $e');
              if (!completer.isCompleted) {
                completer.completeError(e);
              }
              subscription.cancel();
            }
          }
        }
      },
      onError: (error) {
        _log.error('generatePostContent', 'Stream error: $error');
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
      _log.error('generatePostContent', 'Failed to send message: $e');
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

  String _buildPrompt({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    required List<SuggestedQuestionModel> questions,
    List<PersonalizeDataModel>? personalization,
  }) {
    final buffer = StringBuffer();

    buffer.writeln('## Agent: $agentTitle');
    buffer.writeln();
    buffer.writeln('### Your Expertise');
    buffer.writeln(agentSummary);
    buffer.writeln();
    buffer.writeln('### Preferred Content Format');
    buffer.writeln(preferredContent.join(', '));
    buffer.writeln();

    if (personalization != null && personalization.isNotEmpty) {
      buffer.writeln('### User Context');
      for (final pref in personalization) {
        buffer.writeln('- ${pref.question}: ${pref.selectedAnswers.join(", ")}');
      }
      buffer.writeln();
    }

    buffer.writeln('### Questions to Answer');
    buffer.writeln('Create a post answering EACH of these questions:');
    buffer.writeln();
    for (final q in questions) {
      buffer.writeln('- [${q.id}] ${q.question}');
    }
    buffer.writeln();
    buffer.writeln('### Task');
    buffer.writeln('Generate ${questions.length} posts, one for each question above.');
    buffer.writeln('Return the exact question ID with each answer.');
    buffer.writeln('Mix single posts and threads where appropriate.');

    return buffer.toString();
  }
}

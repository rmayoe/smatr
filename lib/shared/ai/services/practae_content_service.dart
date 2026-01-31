import 'dart:async';

import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/functions/generate_practae_content_function.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/ai/models/practae_content_result.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('PractaeContentService');

/// Interface for PractaeContentService to enable dependency injection and testing.
abstract class IPractaeContentService {
  /// Generate content for a practae based on the learning plan's roadmap
  Future<PractaeContentResult> generateContent({
    required String planTitle,
    required String planSummary,
    required List<SectionRoadmapModel> roadmap,
    required List<String> completedRoadmapIds,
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
      // Note: Don't use onlyFunctionCalls - it can cause Content format issues
    );
  }

  @override
  /// Generate content for a practae based on the learning plan's roadmap
  Future<PractaeContentResult> generateContent({
    required String planTitle,
    required String planSummary,
    required List<SectionRoadmapModel> roadmap,
    required List<String> completedRoadmapIds,
  }) async {
    // Clear chat history to avoid any stale/corrupted state
    clearHistory();

    final prompt = _buildGenerationPrompt(
      planTitle: planTitle,
      planSummary: planSummary,
      roadmap: roadmap,
      completedRoadmapIds: completedRoadmapIds,
    );

    _log.debug('generateContent', 'Generating content for plan: $planTitle');
    _log.debug('generateContent', 'Prompt length: ${prompt.length}');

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
          'generateContent',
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
              _log.error('generateContent', 'Failed to parse function response: $e');
              if (!completer.isCompleted) {
                completer.completeError(e);
              }
              subscription.cancel();
            }
          }
        }
      },
      onError: (error) {
        _log.error('generateContent', 'Stream error: $error');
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
      _log.error('generateContent', 'Failed to send message: $e');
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

  /// Build the prompt for generating practae content
  String _buildGenerationPrompt({
    required String planTitle,
    required String planSummary,
    required List<SectionRoadmapModel> roadmap,
    required List<String> completedRoadmapIds,
  }) {
    final buffer = StringBuffer();

    buffer.writeln('## Learning Plan: $planTitle');
    buffer.writeln();
    buffer.writeln('### Summary');
    buffer.writeln(planSummary);
    buffer.writeln();
    buffer.writeln('### Roadmap Progress');
    buffer.writeln();

    for (final section in roadmap) {
      buffer.writeln('**${section.title}** - ${section.desc}');
      for (final item in section.roadmaps) {
        final isCompleted = completedRoadmapIds.contains(item.id);
        final status = isCompleted ? '✓' : '○';
        buffer.writeln('  [$status] ${item.title} (ID: ${item.id})');
      }
      buffer.writeln();
    }

    buffer.writeln('### Task');
    buffer.writeln(
      'Generate learning content for the NEXT uncompleted roadmap item (marked with ○).',
    );
    buffer.writeln('If all items are completed, generate a review/recap session.');

    return buffer.toString();
  }
}

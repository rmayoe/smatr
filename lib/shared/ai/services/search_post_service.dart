import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/ai/models/search_post_result.dart';
import 'package:practae/shared/ai/models/search_result.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/domain/models/post_content.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('SearchPostService');

/// Interface for SearchPostService
abstract class ISearchPostService {
  Future<void> init();
  Future<SearchPostResult> generateGroundedPost({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  });
}

/// AI service for generating posts grounded with Google Search results
/// Similar pattern to ImagePostService but uses grounding instead of image output
class SearchPostService extends BaseGeminiService implements ISearchPostService {
  @override
  List<BaseFunctionCall> get functionDeclarations => []; // No function calls needed

  @override
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString(
      'assets/prompts/search_post_system.txt',
    );

    await initialize(
      systemPromptText: systemPrompt,
      modelName: 'gemini-3-flash-preview', // Supports grounding
      useGoogleSearch: true, // Enable Google Search grounding
    );
  }

  @override
  Future<SearchPostResult> generateGroundedPost({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  }) async {
    clearHistory();

    final prompt = _buildPrompt(
      agentTitle: agentTitle,
      agentSummary: agentSummary,
      preferredContent: preferredContent,
      personalization: personalization,
    );

    _log.debug('generateGroundedPost', 'Generating grounded post for: ${preferredContent.take(3).join(", ")}');

    final completer = Completer<SearchPostResult>();

    late StreamSubscription<GeminiResponse> subscription;
    subscription = responseStream.listen(
      (response) {
        _log.debug('generateGroundedPost', 'Received response');

        try {
          // Extract text from parts (like ImagePostService does)
          final textParts = <String>[];
          for (final part in response.parts) {
            if (part is TextPart) {
              textParts.add(part.text);
            }
          }

          // Build post contents
          final contents = textParts.indexed
              .map((e) => PostContent(text: e.$2, index: e.$1))
              .toList();

          // Parse grounding metadata
          final gm = response.groundingMetadata;
          final searchResults = SearchResult.parseFromChunks(
            gm?['groundingChunks'] as List<dynamic>?,
          );

          final searchQueries = (gm?['webSearchQueries'] as List<dynamic>?)
                  ?.map((q) => q.toString())
                  .toList() ??
              [];

          final searchEntryPoint = gm?['searchEntryPoint'] as Map<String, dynamic>?;
          final searchSuggestionHtml = searchEntryPoint?['renderedContent'] as String?;

          final result = SearchPostResult(
            contents: contents,
            searchResults: searchResults,
            searchSuggestionHtml: searchSuggestionHtml,
            searchQueries: searchQueries,
            score: 1.0, // Grounded posts get high score
          );

          if (!completer.isCompleted && contents.isNotEmpty) {
            completer.complete(result);
          }
          subscription.cancel();
        } catch (e) {
          _log.error('generateGroundedPost', 'Failed to parse response: $e');
          if (!completer.isCompleted) {
            completer.completeError(e);
          }
          subscription.cancel();
        }
      },
      onError: (error) {
        _log.error('generateGroundedPost', 'Stream error: $error');
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
    );

    try {
      await sendMessage(prompt);
    } catch (e) {
      _log.error('generateGroundedPost', 'Failed to send message: $e');
      subscription.cancel();
      rethrow;
    }

    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {
        subscription.cancel();
        throw TimeoutException('Grounded post generation timed out');
      },
    );
  }

  String _buildPrompt({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  }) {
    final topicsFormatted = preferredContent.map((t) => '- $t').join('\n');

    // Format personalization data
    String personalizationSection = '';
    if (personalization != null && personalization.isNotEmpty) {
      final personalizationLines = StringBuffer();
      personalizationLines.writeln('\n### Student Context');
      for (final pref in personalization) {
        final answers = pref.selectedAnswers.join(', ');
        personalizationLines.writeln('- ${pref.question}: $answers');
      }
      personalizationSection = personalizationLines.toString();
    }

    return '''
## Agent: $agentTitle

### Summary
$agentSummary

### Preferred Topics
$topicsFormatted
$personalizationSection

### Task
Generate an educational post about one of these topics. Use Google Search to find highly relevant, credible sources that support the content.

The search results should be:
- Extremely related to the specific topic
- From authoritative sources (educational sites, research papers, official documentation)
- Helpful for users who want to learn more

For math/science topics: Link to visual explanations, formula references, or step-by-step guides.
For language/literature: Link to examples, analysis, or learning resources.
For general topics: Link to comprehensive articles or trusted encyclopedic sources.

Keep the post concise (1-3 sentences) and engaging.
''';
  }
}

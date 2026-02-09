import 'dart:async';

import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/functions/generate_discover_article_function.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('DiscoverArticleService');

class DiscoverArticleResult {
  final String title;
  final String body;

  DiscoverArticleResult({required this.title, required this.body});
}

/// AI service for generating short articles from discover more questions
class DiscoverArticleService extends BaseGeminiService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [GenerateDiscoverArticleFunction()];

  /// Initialize the discover article service with system prompt
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/discover_article_system.txt');
    await initialize(systemPromptText: systemPrompt, onlyFunctionCalls: true);
  }

  /// Generate article for a discover more question
  Future<DiscoverArticleResult> generateArticle({
    required String question,
    required String postTitle,
    required String postContext,
  }) async {
    clearHistory();

    final prompt =
        '''
Question to explore: $question

Context from the original post:
Title: $postTitle
Content: $postContext

Go straight to point when answering this question
''';

    _log.debug('generateArticle', 'Generating article for: $question');

    final completer = Completer<DiscoverArticleResult>();
    late StreamSubscription<GeminiResponse> subscription;

    subscription = responseStream.listen(
      (response) {
        if (response.functionCalls.isNotEmpty) {
          final call = response.functionCalls.first;
          if (call.name == 'generate_discover_article') {
            final title = call.args['title'] as String? ?? 'Untitled';
            final body = call.args['body'] as String? ?? '';
            _log.debug('generateArticle', 'Generated article: $title (${body.length} chars)');
            completer.complete(DiscoverArticleResult(title: title, body: body));
            subscription.cancel();
          }
        }
      },
      onError: (error) {
        _log.error('generateArticle', 'Error generating article: $error');
        completer.completeError(error);
        subscription.cancel();
      },
    );

    await sendMessage(prompt);
    return completer.future;
  }
}

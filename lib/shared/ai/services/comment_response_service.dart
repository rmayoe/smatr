import 'dart:async';

import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('CommentResponseService');

/// Interface for CommentResponseService
abstract class ICommentResponseService {
  Future<void> init();
  Future<String> generateResponse({
    required String postTitle,
    required String postContent,
    required String userComment,
  });
}

/// AI service for generating responses to user comments
class CommentResponseService extends BaseGeminiService implements ICommentResponseService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [];

  @override
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/comment_response_system.txt');
    await initialize(systemPromptText: systemPrompt);
  }

  @override
  Future<String> generateResponse({
    required String postTitle,
    required String postContent,
    required String userComment,
  }) async {
    clearHistory();

    final prompt =
        '''
Post Title: $postTitle

Post Content:
$postContent

User's Comment:
$userComment

Please provide a helpful response to this comment.
''';

    _log.debug('generateResponse', 'Generating response for comment on post: $postTitle');

    final completer = Completer<String>();

    late StreamSubscription<GeminiResponse> subscription;
    subscription = responseStream.listen(
      (response) {
        if (response.text != null && response.text!.isNotEmpty) {
          if (!completer.isCompleted) {
            completer.complete(response.text);
          }
          subscription.cancel();
        }
      },
      onError: (error) {
        _log.error('generateResponse', 'Stream error: $error');
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
    );

    await sendMessage(prompt);

    return completer.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        subscription.cancel();
        throw TimeoutException('AI response generation timed out');
      },
    );
  }
}

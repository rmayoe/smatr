import 'dart:math';

import 'package:practae/shared/domain/models/post_content.dart';

/// Result model for a single AI-generated feed post
class FeedContentResult {
  final List<PostContent> contents;
  final double score; // 0.0 to 1.0, higher = more priority
  final List<String> discoverMoreQuestions; // Curiosity-sparking questions

  const FeedContentResult({
    required this.contents,
    required this.score,
    this.discoverMoreQuestions = const [],
  });

  /// Whether this is a thread (multiple content pieces)
  bool get isThread => contents.length > 1;

  /// Parse from Gemini function call response
  /// Contents format: List<List<String>> where outer list = different posts, inner list = thread content
  /// Returns a list of FeedContentResult, one per post
  static List<FeedContentResult> parseAllFromFunctionResponse(Map<String, Object?> args) {
    final rawContents = args['contents'] as List<dynamic>? ?? [];
    final rawScores = args['scores'] as List<dynamic>? ?? [];
    final rawDiscoverMore = args['discoverMore'] as List<dynamic>? ?? [];
    final results = <FeedContentResult>[];
    final random = Random();

    for (int postIndex = 0; postIndex < rawContents.length; postIndex++) {
      final postContent = rawContents[postIndex];
      final threadItems = postContent as List<dynamic>? ?? [];
      final contents = <PostContent>[];

      for (int i = 0; i < threadItems.length; i++) {
        final text = threadItems[i].toString();
        if (text.isNotEmpty) {
          contents.add(PostContent(text: text, index: i));
        }
      }

      // Only add if we have content
      if (contents.isNotEmpty) {
        // Get score from AI or generate random
        final score = postIndex < rawScores.length
            ? (rawScores[postIndex] as num).toDouble().clamp(0.0, 1.0)
            : random.nextDouble();

        // Parse discover more questions for this post
        final discoverQuestions = <String>[];
        if (postIndex < rawDiscoverMore.length) {
          final rawQuestions = rawDiscoverMore[postIndex] as List<dynamic>? ?? [];
          discoverQuestions.addAll(
            rawQuestions
                .map((q) => q.toString().trim())
                .where((q) => q.isNotEmpty)
                .take(5),
          );
        }

        results.add(FeedContentResult(
          contents: contents,
          score: score,
          discoverMoreQuestions: discoverQuestions,
        ));
      }
    }

    return results;
  }
}

import 'dart:math';

import 'package:practae/shared/domain/models/post_content.dart';

/// Result model for a single AI-generated feed post
class FeedContentResult {
  final List<PostContent> contents;
  final double score; // 0.0 to 1.0, higher = more priority
  final List<String> discoverMoreQuestions; // Curiosity-sparking questions
  final int imageNeed; // 0-10 score for whether post needs an image
  final String? imageAim; // Purpose/description of what image should show (only if imageNeed > 5)
  final String? questionId; // ID of the question this post answers

  const FeedContentResult({
    required this.contents,
    required this.score,
    this.discoverMoreQuestions = const [],
    this.imageNeed = 0,
    this.imageAim,
    this.questionId,
  });

  /// Whether this post should have an image generated
  bool get shouldGenerateImage => imageNeed > 5 && imageAim != null && imageAim!.isNotEmpty;

  /// Whether this is a thread (multiple content pieces)
  bool get isThread => contents.length > 1;

  /// Parse from Gemini function call response
  /// Contents format: List<List<String>> where outer list = different posts, inner list = thread content
  /// Returns a list of FeedContentResult, one per post
  static List<FeedContentResult> parseAllFromFunctionResponse(Map<String, Object?> args) {
    final rawContents = args['contents'] as List<dynamic>? ?? [];
    final rawQuestionIds = args['questionIds'] as List<dynamic>? ?? [];
    final rawScores = args['scores'] as List<dynamic>? ?? [];
    final rawDiscoverMore = args['discoverMore'] as List<dynamic>? ?? [];
    final rawImageNeeds = args['imageNeeds'] as List<dynamic>? ?? [];
    final rawImageAims = args['imageAims'] as List<dynamic>? ?? [];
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
            rawQuestions.map((q) => q.toString().trim()).where((q) => q.isNotEmpty).take(5),
          );
        }

        // Parse image need score (0-10)
        final imageNeed = postIndex < rawImageNeeds.length
            ? (rawImageNeeds[postIndex] as num).toInt().clamp(0, 10)
            : 0;

        // Parse image aim (only relevant if imageNeed > 5)
        String? imageAim;
        if (imageNeed > 5 && postIndex < rawImageAims.length) {
          final rawAim = rawImageAims[postIndex]?.toString().trim() ?? '';
          if (rawAim.isNotEmpty) {
            imageAim = rawAim;
          }
        }

        // Parse question ID
        String? questionId;
        if (postIndex < rawQuestionIds.length) {
          final rawId = rawQuestionIds[postIndex]?.toString().trim() ?? '';
          if (rawId.isNotEmpty) {
            questionId = rawId;
          }
        }

        results.add(
          FeedContentResult(
            contents: contents,
            score: score,
            discoverMoreQuestions: discoverQuestions,
            imageNeed: imageNeed,
            imageAim: imageAim,
            questionId: questionId,
          ),
        );
      }
    }

    return results;
  }
}

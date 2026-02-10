import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:practae/shared/ai/services/feed_content_service.dart';
import 'package:practae/shared/ai/services/image_post_service.dart';
import 'package:practae/shared/ai/services/search_post_service.dart';
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/shared/data/repositories/post_repository.dart';
import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/post_model.dart';
import 'package:practae/shared/utils/logg.dart';
import 'package:uuid/uuid.dart';

const _log = AppLog('FeedGenerationService');

/// Service responsible for generating social feed posts
/// Maintains 12 unread posts per agent bank
/// Max 70 total posts shared, max 12 per agent
class FeedGenerationService {
  final PostRepository _postRepo;
  final IAgentRepository _agentRepo;
  final IFeedContentService _contentService;
  final IImagePostService _imageService;
  final ISearchPostService _searchService;
  bool generatingInProgress = false;

  // Stream controller for loading state
  final StreamController<bool> _loadingController = StreamController<bool>.broadcast();

  // Stream controller for image updates - emits postId when image is ready
  final StreamController<String> _imageUpdateController = StreamController<String>.broadcast();

  /// Stream that emits true when generation starts, false when complete
  Stream<bool> get isGenerating => _loadingController.stream;

  /// Stream that emits postId when an image has been generated for that post
  Stream<String> get onImageGenerated => _imageUpdateController.stream;

  static const int minActivePosts = 10;
  static const int maxTotalPosts = 70;
  static const int maxPerAgent = 12;
  static const int unreadPerAgent = 5; // Target unread count per agent
  static const int searchPostsPerAgent = 1; // Generate 1 search post per batch

  FeedGenerationService(
    this._postRepo,
    this._agentRepo,
    this._contentService,
    this._imageService,
    this._searchService,
  );

  /// Dispose the stream controller
  void dispose() {
    _loadingController.close();
    _imageUpdateController.close();
  }

  /// Check if feed needs more posts and generate if needed
  /// Ensures each agent has 12 unread posts
  /// Uses Future.wait for parallel generation across agents
  Future<void> ensureFeedHasEnoughPosts() async {
    if (generatingInProgress) return;
    generatingInProgress = true;
    _loadingController.add(true); // Notify loading started

    try {
      final allAgents = _agentRepo.getAll().where((a) => !a.isRetired).toList();

      // Collect agents that need posts
      final agentsNeedingPosts = <(AgentModel, int)>[];
      for (final agent in allAgents) {
        final unreadCount = _getUnreadCountForAgent(agent.id);
        if (unreadCount < unreadPerAgent) {
          agentsNeedingPosts.add((agent, unreadPerAgent - unreadCount));
        }
      }

      // Generate text posts for all agents SEQUENTIALLY
      // The AI service shares a single chat session, so parallel calls cause
      // clearHistory() to reset another agent's context, mixing up posts
      // Each returns a list of (agentTitle, postId, imageAim) for posts needing images
      if (agentsNeedingPosts.isNotEmpty) {
        final allPostsNeedingImages = <(String, String, String, String)>[];
        for (final (agent, count) in agentsNeedingPosts) {
          final postsNeedingImages = await _generatePostsForAgent(agent, count);
          allPostsNeedingImages.addAll(postsNeedingImages);
        }

        // Generate images SEQUENTIALLY in background (fire-and-forget)
        // This prevents concurrent image generation which causes mismatches
        if (allPostsNeedingImages.isNotEmpty) {
          _generateImagesSequentially(allPostsNeedingImages);
        }
      }
    } finally {
      generatingInProgress = false;
      _loadingController.add(false); // Notify loading complete
    }
  }

  /// Get count of unread posts for an agent
  int _getUnreadCountForAgent(String agentId) {
    return _postRepo.getPostsForAgent(agentId).where((p) => !p.viewed).length;
  }

  /// Generate posts for a single agent using AI
  /// Posts are created immediately, returns list of posts needing images
  /// Returns: List of (agentTitle, postId, postContent, imageAim) tuples
  Future<List<(String agentTitle, String postId, String postContent, String imageAim)>>
  _generatePostsForAgent(AgentModel agent, int postCount) async {
    final postsNeedingImages = <(String, String, String, String)>[];

    try {
      // Get unanswered questions
      final unansweredQuestions = agent.getUnansweredQuestions();

      if (unansweredQuestions.isEmpty) {
        _log.debug('_generatePostsForAgent', 'No unanswered questions for ${agent.title}');
        return postsNeedingImages;
      }

      // Pick questions to answer (up to postCount)
      final questionsToAnswer = unansweredQuestions.take(postCount).toList();

      _log.debug(
        '_generatePostsForAgent',
        'Generating ${questionsToAnswer.length} posts for agent: ${agent.title}',
      );

      // Generate all posts with integrated image need assessments
      final contentResults = await _contentService.generatePostContent(
        agentTitle: agent.title,
        agentSummary: agent.summary.summary,
        preferredContent: agent.preferredContent,
        questions: questionsToAnswer,
        personalization: agent.personalization,
      );

      // FIRST: Create all posts immediately (no waiting for images)
      for (final result in contentResults) {
        final postId = const Uuid().v4();
        final postContent = result.contents.map((c) => c.text).join('\n');

        // Find the original question text from the questionId
        String? questionText;
        if (result.questionId != null) {
          final matchingQ = questionsToAnswer.where((q) => q.id == result.questionId).firstOrNull;
          questionText = matchingQ?.question;
        }

        final post = PostModel(
          id: postId,
          title: agent.title,
          contents: result.contents,
          date: _randomTimeToday(),
          agentId: agent.id,
          agentTitle: agent.title,
          agentName: agent.agentName,
          viewed: false,
          impressions: 0,
          score: result.score,
          imagePath: null, // Initially no image
          discoverMoreQuestions: result.discoverMoreQuestions,
          questionId: result.questionId,
          question: questionText,
        );

        await _postRepo.create(post);

        // Queue for image generation if needed (score > 5 and has aim)
        if (result.shouldGenerateImage) {
          postsNeedingImages.add((agent.title, postId, postContent, result.imageAim!));
        }
      }

      _log.debug(
        '_generatePostsForAgent',
        'Created ${contentResults.length} posts for ${agent.title}, ${postsNeedingImages.length} need images',
      );

      // Generate search posts (1 per batch) - posts with grounded search results
      // final searchPostCount = min(searchPostsPerAgent, postCount);
      // for (int i = 0; i < searchPostCount; i++) {
      //   try {
      //     final searchResult = await _searchService.generateGroundedPost(
      //       agentTitle: agent.title,
      //       agentSummary: agent.summary.summary,
      //       preferredContent: agent.preferredContent,
      //       personalization: agent.personalization,
      //     );

      //     // Get the first search result URL and title if available
      //     String? searchResultUrl;
      //     String? searchResultTitle;
      //     if (searchResult.searchResults.isNotEmpty) {
      //       searchResultUrl = searchResult.searchResults.first.uri;
      //       searchResultTitle = searchResult.searchResults.first.title;
      //     }

      //     final post = PostModel(
      //       id: const Uuid().v4(),
      //       title: agent.title,
      //       contents: searchResult.contents,
      //       date: _randomTimeToday(),
      //       agentId: agent.id,
      //       agentTitle: agent.title,
      //       agentName: agent.agentName,
      //       viewed: false,
      //       impressions: 0,
      //       score: searchResult.score + 0.15, // Boost search posts slightly more
      //       imagePath: null,
      //       searchResultUrl: searchResultUrl,
      //       searchResultTitle: searchResultTitle,
      //     );
      //     await _postRepo.create(post);

      //     _log.debug('_generatePostsForAgent', 'Created search post for ${agent.title}');
      //   } catch (e) {
      //     _log.error('_generatePostsForAgent', 'Failed to generate search post: $e');
      //     // Continue if search post fails
      //   }
      // }
    } catch (e) {
      _log.error('_generatePostsForAgent', 'Failed to generate posts for ${agent.title}: $e');
      // No fallback - just log and continue
    }

    return postsNeedingImages;
  }

  /// Generate images SEQUENTIALLY in background (async, non-blocking)
  /// This prevents concurrent image generation which causes topic/image mismatches
  Future<void> _generateImagesSequentially(
    List<(String agentTitle, String postId, String postContent, String imageAim)>
    postsNeedingImages,
  ) async {
    _log.debug(
      '_generateImagesSequentially',
      'Starting sequential image generation for ${postsNeedingImages.length} posts',
    );

    for (final (agentTitle, postId, postContent, imageAim) in postsNeedingImages) {
      try {
        final post = _postRepo.get(postId);
        if (post == null) {
          _log.debug('_generateImagesSequentially', 'Post $postId not found, skipping image');
          continue;
        }

        final imageData = await _imageService.generateImageForPost(
          agentTitle: agentTitle,
          postContent: postContent,
          imageAim: imageAim,
        );

        if (imageData != null) {
          final imagePath = await _saveImageToFile(imageData);

          // Update post with image path and boosted score
          final updatedPost = post.copyWith(
            imagePath: imagePath,
            score: post.score + 0.1, // Boost score for having image
          );
          await _postRepo.update(updatedPost);

          // Notify listeners that image is ready for this post
          _imageUpdateController.add(postId);

          _log.debug(
            '_generateImagesSequentially',
            'Generated image for post $postId ($agentTitle)',
          );
        }
      } catch (e) {
        _log.error('_generateImagesSequentially', 'Failed to generate image for post $postId: $e');
        // Continue with next post if one fails
      }
    }

    _log.debug('_generateImagesSequentially', 'Completed image generation');
  }

  /// Save image bytes to app documents directory
  Future<String> _saveImageToFile(Uint8List imageData) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'post_${const Uuid().v4()}.png';
    final file = File('${directory.path}/images/$fileName');

    // Create images directory if it doesn't exist
    await file.parent.create(recursive: true);

    // Write image data to file
    await file.writeAsBytes(imageData);

    return file.path;
  }

  /// Generate random DateTime between midnight today and now
  DateTime _randomTimeToday() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final diffSeconds = now.difference(midnight).inSeconds;

    if (diffSeconds <= 0) return now;

    final randomSeconds = Random().nextInt(diffSeconds);
    return midnight.add(Duration(seconds: randomSeconds));
  }

  /// Called when an agent is deleted - remove all posts
  Future<void> onAgentDeleted(String agentId) async {
    await _postRepo.deleteAllForAgent(agentId);
  }
}

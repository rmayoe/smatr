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
  bool _generatingInProgress = false;

  // Stream controller for loading state
  final StreamController<bool> _loadingController = StreamController<bool>.broadcast();

  /// Stream that emits true when generation starts, false when complete
  Stream<bool> get isGenerating => _loadingController.stream;

  static const int minActivePosts = 10;
  static const int maxTotalPosts = 70;
  static const int maxPerAgent = 12;
  static const int unreadPerAgent = 12; // Target unread count per agent
  static const int imagePostsPerAgent = 2; // Generate 2 image posts per batch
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
  }

  /// Check if feed needs more posts and generate if needed
  /// Ensures each agent has 12 unread posts
  Future<void> ensureFeedHasEnoughPosts() async {
    if (_generatingInProgress) return;
    _generatingInProgress = true;
    _loadingController.add(true); // Notify loading started

    try {
      final allAgents = _agentRepo.getAll().where((a) => !a.isRetired).toList();

      // Check per-agent unread counts
      for (final agent in allAgents) {
        final unreadCount = _getUnreadCountForAgent(agent.id);
        if (unreadCount < unreadPerAgent) {
          final needed = unreadPerAgent - unreadCount;
          await _generatePostsForAgent(agent, needed);
        }
      }
    } finally {
      _generatingInProgress = false;
      _loadingController.add(false); // Notify loading complete
    }
  }

  /// Get count of unread posts for an agent
  int _getUnreadCountForAgent(String agentId) {
    return _postRepo.getPostsForAgent(agentId).where((p) => !p.viewed).length;
  }

  /// Generate posts for a single agent using AI
  Future<void> _generatePostsForAgent(AgentModel agent, int postCount) async {
    try {
      _log.debug('_generatePostsForAgent', 'Generating $postCount posts for agent: ${agent.title}');

      // Generate regular text posts
      final contentResults = await _contentService.generatePostContent(
        agentTitle: agent.title,
        agentSummary: agent.summary.summary,
        preferredContent: agent.preferredContent,
        postCount: postCount,
        personalization: agent.personalization,
      );

      // Create a post for each result
      for (final result in contentResults) {
        final post = PostModel(
          id: const Uuid().v4(),
          title: agent.title,
          contents: result.contents,
          date: _randomTimeToday(),
          agentId: agent.id,
          agentTitle: agent.title,
          agentName: agent.agentName,
          viewed: false,
          impressions: 0,
          score: result.score,
          imagePath: null,
          discoverMoreQuestions: result.discoverMoreQuestions,
        );

        await _postRepo.create(post);
      }

      _log.debug(
        '_generatePostsForAgent',
        'Created ${contentResults.length} text posts for ${agent.title}',
      );

      // Generate image posts (1-2 per batch)
      final imagePostCount = min(imagePostsPerAgent, postCount);
      for (int i = 0; i < imagePostCount; i++) {
        try {
          final imageResult = await _imageService.generatePostWithImage(
            agentTitle: agent.title,
            agentSummary: agent.summary.summary,
            preferredContent: agent.preferredContent,
            personalization: agent.personalization,
          );

          // Save image to file if present
          String? imagePath;
          if (imageResult.hasImage) {
            imagePath = await _saveImageToFile(imageResult.imageData!);
          }

          final post = PostModel(
            id: const Uuid().v4(),
            title: agent.title,
            contents: imageResult.contents,
            date: _randomTimeToday(),
            agentId: agent.id,
            agentTitle: agent.title,
            agentName: agent.agentName,
            viewed: false,
            impressions: 0,
            score: imageResult.score + 0.1, // Boost image posts
            imagePath: imagePath,
          );
          await _postRepo.create(post);

          _log.debug('_generatePostsForAgent', 'Created image post for ${agent.title}');
        } catch (e) {
          _log.error('_generatePostsForAgent', 'Failed to generate image post: $e');
          // Continue with text posts if image fails
        }
      }

      // Generate search posts (1 per batch) - posts with grounded search results
      final searchPostCount = min(searchPostsPerAgent, postCount);
      for (int i = 0; i < searchPostCount; i++) {
        try {
          final searchResult = await _searchService.generateGroundedPost(
            agentTitle: agent.title,
            agentSummary: agent.summary.summary,
            preferredContent: agent.preferredContent,
            personalization: agent.personalization,
          );

          // Get the first search result URL and title if available
          String? searchResultUrl;
          String? searchResultTitle;
          if (searchResult.searchResults.isNotEmpty) {
            searchResultUrl = searchResult.searchResults.first.uri;
            searchResultTitle = searchResult.searchResults.first.title;
          }

          final post = PostModel(
            id: const Uuid().v4(),
            title: agent.title,
            contents: searchResult.contents,
            date: _randomTimeToday(),
            agentId: agent.id,
            agentTitle: agent.title,
            agentName: agent.agentName,
            viewed: false,
            impressions: 0,
            score: searchResult.score + 0.15, // Boost search posts slightly more
            imagePath: null,
            searchResultUrl: searchResultUrl,
            searchResultTitle: searchResultTitle,
          );
          await _postRepo.create(post);

          _log.debug('_generatePostsForAgent', 'Created search post for ${agent.title}');
        } catch (e) {
          _log.error('_generatePostsForAgent', 'Failed to generate search post: $e');
          // Continue if search post fails
        }
      }
    } catch (e) {
      _log.error('_generatePostsForAgent', 'Failed to generate posts for ${agent.title}: $e');
      // No fallback - just log and continue
    }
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

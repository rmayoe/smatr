import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/shared/data/repositories/post_repository.dart';
import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/post_model.dart';
import 'package:practae/shared/services/feed_generation_service.dart';

part 'feeds_state.dart';

/// Cubit for managing the social feed
/// Uses Cubit pattern (methods) but named "Bloc" per project convention
class FeedsBloc extends Cubit<FeedsState> {
  final PostRepository _postRepository;
  final IAgentRepository _agentRepository;
  final FeedGenerationService _generationService;
  StreamSubscription<bool>? _generatingSubscription;
  StreamSubscription<String>? _imageUpdateSubscription;

  FeedsBloc({required PostRepository postRepository})
    : _postRepository = postRepository,
      _agentRepository = gi<IAgentRepository>(),
      _generationService = gi<FeedGenerationService>(),
      super(const FeedsState(status: CubitStatus.loading)) {
    // Listen to generation stream
    _generatingSubscription = _generationService.isGenerating.listen((isGenerating) {
      emit(state.copyWith(isGenerating: isGenerating));
      if (!isGenerating && state.status == CubitStatus.success) {
        // Reload posts when generation completes
        _reloadPosts();
      }
    });

    // Listen to image updates - refresh specific post when image is ready
    _imageUpdateSubscription = _generationService.onImageGenerated.listen((postId) {
      _refreshPostWithImage(postId);
    });
  }

  /// Refresh a specific post when its image is generated
  void _refreshPostWithImage(String postId) {
    final updatedPost = _postRepository.get(postId);
    if (updatedPost == null) return;

    final updatedPosts = state.posts.map((p) {
      if (p.id == postId) return updatedPost;
      return p;
    }).toList();

    emit(state.copyWith(posts: updatedPosts));
  }

  /// Private reload without loading state change
  void _reloadPosts() {
    final posts = _postRepository.getFeedPosts();
    emit(state.copyWith(posts: posts));
  }

  /// Poll for new posts without changing loading state
  /// Called periodically to check for newly generated posts
  void pollForNewPosts() {
    if (state.status != CubitStatus.success) return;
    final posts = _postRepository.getFeedPosts();
    if (posts.length != state.posts.length) {
      emit(state.copyWith(posts: posts));
    }
  }

  /// Load feed posts (randomized, filtered)
  /// Ensures enough posts exist before loading
  Future<void> loadFeed() async {
    emit(state.copyWith(status: CubitStatus.loading, isGenerating: true));
    try {
      // Ensure we have enough posts first
      await _generationService.ensureFeedHasEnoughPosts();

      // if (_generationService.generatingInProgress) return;

      final posts = _postRepository.getFeedPosts();

      emit(
        state.copyWith(
          posts: posts,
          status: CubitStatus.success,
          hasMore: posts.length >= 30,
          isGenerating: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: CubitStatus.error, errorMessage: e.toString(), isGenerating: false),
      );
    }
  }

  /// Refresh feed (re-fetch and re-randomize)
  /// Checks if new posts needed
  Future<void> refreshFeed() async {
    emit(state.copyWith(status: CubitStatus.loading, isGenerating: true));
    try {
      // Check if new posts needed
      await _generationService.ensureFeedHasEnoughPosts();

      final posts = _postRepository.getFeedPosts();
      emit(state.copyWith(posts: posts, status: CubitStatus.success, isGenerating: false));
    } catch (e) {
      emit(
        state.copyWith(status: CubitStatus.error, errorMessage: e.toString(), isGenerating: false),
      );
    }
  }

  /// Mark a post as viewed and its question as answered
  Future<void> markPostViewed(String postId) async {
    await _postRepository.markAsViewed(postId);

    // Get the post to find the question ID
    final post = state.posts.firstWhere((p) => p.id == postId, orElse: () => state.posts.first);

    // Mark question as answered if the post has a questionId
    if (post.id == postId && post.questionId != null) {
      await _markQuestionAsAnswered(post.agentId, post.questionId!);
    }

    // Update local state
    final updatedPosts = state.posts.map((p) {
      if (p.id == postId) return p.copyWith(viewed: true);
      return p;
    }).toList();
    emit(state.copyWith(posts: updatedPosts));
  }

  /// Add question to agent's answeredQuestions list
  Future<void> _markQuestionAsAnswered(String agentId, String questionId) async {
    final AgentModel? agent = await _agentRepository.get(agentId);
    if (agent == null) return;

    // Skip if already answered
    if (agent.answeredQuestions.contains(questionId)) return;

    await _agentRepository.update(
      agent.copyWith(answeredQuestions: [...agent.answeredQuestions, questionId]),
    );
  }

  /// Increment impression count for a post
  /// Post stays visible until next refresh (delayed disappearance)
  Future<void> incrementPostImpression(String postId) async {
    // Check if already at max impressions to avoid unnecessary updates
    final post = state.posts.firstWhere((p) => p.id == postId, orElse: () => state.posts.first);
    if (post.id != postId) return;

    // Only increment if not already at threshold
    if (post.viewed && post.impressions >= 2) return;

    await _postRepository.incrementImpressions(postId);

    // Update local state but keep post visible (delayed disappearance)
    final updatedPosts = state.posts.map((p) {
      if (p.id == postId) {
        return p.copyWith(impressions: p.impressions + 1);
      }
      return p;
    }).toList();

    emit(state.copyWith(posts: updatedPosts));
  }

  @override
  Future<void> close() {
    _generatingSubscription?.cancel();
    _imageUpdateSubscription?.cancel();
    return super.close();
  }
}

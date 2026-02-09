import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/shared/data/repositories/post_repository.dart';
import 'package:practae/shared/domain/models/post_model.dart';
import 'package:practae/shared/services/feed_generation_service.dart';

part 'feeds_state.dart';

/// Cubit for managing the social feed
/// Uses Cubit pattern (methods) but named "Bloc" per project convention
class FeedsBloc extends Cubit<FeedsState> {
  final PostRepository _postRepository;
  final FeedGenerationService _generationService;
  StreamSubscription<bool>? _generatingSubscription;

  FeedsBloc({required PostRepository postRepository})
    : _postRepository = postRepository,
      _generationService = gi<FeedGenerationService>(),
      super(const FeedsState()) {
    // Listen to generation stream
    _generatingSubscription = _generationService.isGenerating.listen((isGenerating) {
      emit(state.copyWith(isGenerating: isGenerating));
      if (!isGenerating && state.status == CubitStatus.success) {
        // Reload posts when generation completes
        _reloadPosts();
      }
    });
  }

  /// Private reload without loading state change
  void _reloadPosts() {
    final posts = _postRepository.getFeedPosts();
    emit(state.copyWith(posts: posts));
  }

  /// Load feed posts (randomized, filtered)
  /// Ensures enough posts exist before loading
  Future<void> loadFeed() async {
    emit(state.copyWith(status: CubitStatus.loading));
    try {
      // Ensure we have enough posts first
      await _generationService.ensureFeedHasEnoughPosts();

      final posts = _postRepository.getFeedPosts();
      emit(state.copyWith(posts: posts, status: CubitStatus.success, hasMore: posts.length >= 30));
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error, errorMessage: e.toString()));
    }
  }

  /// Refresh feed (re-fetch and re-randomize)
  /// Checks if new posts needed
  Future<void> refreshFeed() async {
    emit(state.copyWith(status: CubitStatus.loading));
    try {
      // Check if new posts needed
      await _generationService.ensureFeedHasEnoughPosts();

      final posts = _postRepository.getFeedPosts();
      emit(state.copyWith(posts: posts, status: CubitStatus.success));
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error, errorMessage: e.toString()));
    }
  }

  /// Mark a post as viewed
  Future<void> markPostViewed(String postId) async {
    await _postRepository.markAsViewed(postId);
    // Update local state
    final updatedPosts = state.posts.map((p) {
      if (p.id == postId) return p.copyWith(viewed: true);
      return p;
    }).toList();
    emit(state.copyWith(posts: updatedPosts));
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
    return super.close();
  }
}

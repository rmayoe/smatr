import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/shared/data/repositories/post_interaction_repository.dart';
import 'package:practae/shared/domain/models/post_comment_model.dart';
import 'package:practae/shared/domain/models/post_model.dart';

part 'post_interaction_state.dart';

/// Cubit for managing post interactions (likes, comments, bookmarks)
class PostInteractionCubit extends Cubit<PostInteractionState> {
  final PostInteractionRepository _repository;

  PostInteractionCubit({required PostInteractionRepository repository})
    : _repository = repository,
      super(const PostInteractionState());

  /// Toggle like on a post
  Future<void> toggleLike(String postId) async {
    try {
      // Optimistic update
      final currentPost = state.postUpdates[postId];
      if (currentPost != null) {
        final optimistic = currentPost.copyWith(
          isLikedByUser: !currentPost.isLikedByUser,
          likeCount: currentPost.isLikedByUser
              ? currentPost.likeCount - 1
              : currentPost.likeCount + 1,
        );
        emit(state.copyWith(postUpdates: {...state.postUpdates, postId: optimistic}));
      }

      // Persist
      final updated = await _repository.toggleLike(postId);
      emit(state.copyWith(postUpdates: {...state.postUpdates, postId: updated}));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  /// Toggle bookmark on a post
  Future<void> toggleBookmark(String postId) async {
    try {
      // Optimistic update
      final currentPost = state.postUpdates[postId];
      if (currentPost != null) {
        final optimistic = currentPost.copyWith(
          isBookmarkedByUser: !currentPost.isBookmarkedByUser,
        );
        emit(state.copyWith(postUpdates: {...state.postUpdates, postId: optimistic}));
      }

      // Persist
      final updated = await _repository.toggleBookmark(postId);
      emit(state.copyWith(postUpdates: {...state.postUpdates, postId: updated}));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  /// Load comments for a post
  Future<void> loadComments(String postId) async {
    emit(state.copyWith(isLoadingComments: true));
    try {
      final comments = _repository.getComments(postId);
      emit(
        state.copyWith(comments: {...state.comments, postId: comments}, isLoadingComments: false),
      );
    } catch (e) {
      emit(state.copyWith(error: e.toString(), isLoadingComments: false));
    }
  }

  /// Add a comment to a post
  Future<void> addComment(
    String postId,
    String text, {
    String? agentName,
    String? agentImagePath,
    String? agentImageUrl,
  }) async {
    if (text.trim().isEmpty) return;

    try {
      // Get current comments list
      final currentComments = List<PostCommentModel>.from(state.comments[postId] ?? []);

      // Create optimistic user comment for immediate display
      final tempId = 'temp-${DateTime.now().millisecondsSinceEpoch}';
      final optimisticComment = PostCommentModel(
        id: tempId,
        postId: postId,
        userId: 'current-user',
        userName: 'You',
        text: text,
        createdAt: DateTime.now(),
        isAiResponse: false,
      );

      // Add user comment immediately and show AI generating state
      emit(
        state.copyWith(
          comments: {
            ...state.comments,
            postId: [optimisticComment, ...currentComments],
          },
          isGeneratingAiResponse: true,
          generatingForUserCommentId: tempId,
          generatingAgentName: agentName,
          generatingAgentImagePath: agentImagePath,
          generatingAgentImageUrl: agentImageUrl,
        ),
      );

      final (updated, userComment, aiComment) = await _repository.addComment(postId, text);

      // Reload comments to get real user comment and AI comment
      final comments = _repository.getComments(postId);

      emit(
        state.copyWith(
          postUpdates: {...state.postUpdates, postId: updated},
          comments: {...state.comments, postId: comments},
          isGeneratingAiResponse: false,
          clearGeneratingFor: true,
          newAiCommentId: aiComment?.id,
        ),
      );
    } catch (e) {
      emit(state.copyWith(error: e.toString(), isGeneratingAiResponse: false));
    }
  }

  /// Clear the new AI comment ID (after animation completes)
  void clearNewAiCommentId() {
    emit(state.copyWith(clearNewAiCommentId: true));
  }

  /// Register a post for interaction tracking
  void registerPost(PostModel post) {
    if (!state.postUpdates.containsKey(post.id)) {
      emit(state.copyWith(postUpdates: {...state.postUpdates, post.id: post}));
    }
  }

  /// Get the current state of a post (with any updates applied)
  PostModel getPostState(PostModel originalPost) {
    return state.postUpdates[originalPost.id] ?? originalPost;
  }

  /// Clear error
  void clearError() {
    emit(state.copyWith(error: null));
  }
}

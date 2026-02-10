import 'dart:async';

import 'package:practae/di.dart';
import 'package:practae/shared/ai/services/comment_response_service.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/shared/data/repositories/post_repository.dart';
import 'package:practae/shared/domain/entities/local/post_comment_local_entity.dart';
import 'package:practae/shared/domain/models/post_comment_model.dart';
import 'package:practae/shared/domain/models/post_model.dart';
import 'package:practae/shared/utils/logg.dart';
import 'package:uuid/uuid.dart';

const _log = AppLog('PostInteractionRepository');

/// Repository for managing post interactions (likes, comments, bookmarks)
class PostInteractionRepository {
  final DatastoreBox<PostCommentLocalEntity> _commentsBox;
  final PostRepository _postRepository;
  final IAgentRepository _agentRepository;
  final AuthService _auth;
  final ICommentResponseService _commentAiService;

  PostInteractionRepository(
    this._commentsBox,
    this._postRepository,
    this._agentRepository,
    this._auth,
    this._commentAiService,
  );

  String? get userId => _auth.userId;
  String get _userName => _auth.auth.currentUser?.displayName ?? 'User';

  static Future<PostInteractionRepository> init() async {
    final datastore = gi<Datastore>();
    final commentsBox = await datastore.openBox<PostCommentLocalEntity>('post_comments');
    final postRepository = gi<PostRepository>();
    final agentRepository = gi<IAgentRepository>();
    final authService = gi<AuthService>();
    final commentAiService = gi<ICommentResponseService>();
    return PostInteractionRepository(
      commentsBox,
      postRepository,
      agentRepository,
      authService,
      commentAiService,
    );
  }

  /// Toggle like on a post
  Future<PostModel> toggleLike(String postId) async {
    final post = _postRepository.get(postId);
    if (post == null) throw Exception('Post not found');

    final updated = post.copyWith(
      isLikedByUser: !post.isLikedByUser,
      likeCount: post.isLikedByUser ? post.likeCount - 1 : post.likeCount + 1,
    );
    await _postRepository.update(updated);
    return updated;
  }

  /// Toggle bookmark on a post
  Future<PostModel> toggleBookmark(String postId) async {
    final post = _postRepository.get(postId);
    if (post == null) throw Exception('Post not found');

    final updated = post.copyWith(isBookmarkedByUser: !post.isBookmarkedByUser);
    await _postRepository.update(updated);
    return updated;
  }

  /// Add a comment to a post and generate AI response
  /// Returns (updatedPost, userComment, aiComment)
  Future<(PostModel, PostCommentModel, PostCommentModel?)> addComment(
    String postId,
    String text,
  ) async {
    // 1. Get post for context
    final post = _postRepository.get(postId);
    if (post == null) throw Exception('Post not found');

    // 2. Create user comment
    final userComment = PostCommentModel(
      id: const Uuid().v4(),
      postId: postId,
      userId: userId ?? 'anonymous',
      userName: _userName,
      text: text,
      createdAt: DateTime.now(),
      isAiResponse: false,
    );

    await _commentsBox.create(userComment.id, PostCommentLocalEntity.fromModel(userComment));

    // 3. Get agent info for AI response representation
    final agent = await _agentRepository.get(post.agentId);
    final agentName = agent?.agentName ?? post.agentName;
    final agentProfileImagePath = agent?.profileImagePath;
    final agentProfileImageUrl = agent?.profileImageUrl;

    // 4. Generate AI response
    PostCommentModel? aiComment;
    try {
      final postContent = post.contents.map((c) => c.text).join('\n\n');
      final aiResponse = await _commentAiService.generateResponse(
        postTitle: post.title,
        postContent: postContent,
        userComment: text,
      );

      aiComment = PostCommentModel(
        id: const Uuid().v4(),
        postId: postId,
        userId: post.agentId,
        userName: agentName,
        text: aiResponse,
        createdAt: DateTime.now(),
        isAiResponse: true,
        agentProfileImagePath: agentProfileImagePath,
        agentProfileImageUrl: agentProfileImageUrl,
        linkedUserCommentId: userComment.id,
      );

      await _commentsBox.create(aiComment.id, PostCommentLocalEntity.fromModel(aiComment));
    } catch (e) {
      // Log error but don't fail - user comment was already saved
      _log.error('addComment', 'Failed to generate AI response: $e');
    }

    // 5. Update comment count (+1 for user, +1 for AI if generated)
    final commentIncrement = aiComment != null ? 2 : 1;
    final updated = post.copyWith(commentCount: post.commentCount + commentIncrement);
    await _postRepository.update(updated);

    return (updated, userComment, aiComment);
  }

  /// Get all comments for a post (newest first)
  List<PostCommentModel> getComments(String postId) {
    return _commentsBox.getAll().where((c) => c.postId == postId).map((c) => c.toModel()).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Delete a comment
  Future<PostModel?> deleteComment(String commentId, String postId) async {
    await _commentsBox.delete(commentId);

    final post = _postRepository.get(postId);
    if (post == null) return null;

    final updated = post.copyWith(
      commentCount: (post.commentCount - 1).clamp(0, post.commentCount),
    );
    await _postRepository.update(updated);
    return updated;
  }

  /// Get all bookmarked posts
  List<PostModel> getBookmarkedPosts() {
    return _postRepository.getAll().where((p) => p.isBookmarkedByUser).toList();
  }

  /// Get all liked posts
  List<PostModel> getLikedPosts() {
    return _postRepository.getAll().where((p) => p.isLikedByUser).toList();
  }
}

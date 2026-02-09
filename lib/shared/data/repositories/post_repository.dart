import 'dart:async';
import 'dart:math';

import 'package:practae/di.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/domain/entities/local/post_local_entity.dart';
import 'package:practae/shared/domain/models/post_model.dart';

/// Repository for managing social feed posts
class PostRepository {
  final DatastoreBox<PostLocalEntity> _box;
  final AuthService _auth;

  PostRepository(this._box, this._auth);

  String? get userId => _auth.userId;

  static Future<PostRepository> init() async {
    final datastore = gi<Datastore>();
    final box = await datastore.openBox<PostLocalEntity>('posts');
    return PostRepository(box, gi<AuthService>());
  }

  /// Get a single post by ID
  PostModel? get(String id) {
    final entity = _box.get(id);
    return entity?.toModel();
  }

  /// Get all posts
  List<PostModel> getAll() {
    return _box.getAll().map((e) => e.toModel()).toList();
  }

  /// Get posts filtered for feed display with smart selection
  /// 2 highest score + 2 random from each agent, then shuffled
  List<PostModel> getFeedPosts() {
    final allPosts = getAll();
    final filtered = allPosts.where((p) => p.shouldShowInFeed).toList();

    // Group by agent
    final Map<String, List<PostModel>> byAgent = {};
    for (final post in filtered) {
      byAgent.putIfAbsent(post.agentId, () => []).add(post);
    }

    final List<PostModel> selected = [];
    final random = Random();

    for (final agentPosts in byAgent.values) {
      if (agentPosts.length <= 4) {
        // Take all if 4 or fewer
        selected.addAll(agentPosts);
      } else {
        // Sort by score descending
        agentPosts.sort((a, b) => b.score.compareTo(a.score));

        // Take top 2 by score
        final top2 = agentPosts.take(2).toList();

        // Get remaining posts (excluding top 2)
        final remaining = agentPosts.skip(2).toList();

        // Pick 2 random from remaining
        remaining.shuffle(random);
        final random2 = remaining.take(2).toList();

        selected.addAll(top2);
        selected.addAll(random2);
      }
    }

    // Final shuffle for mixed feed
    selected.shuffle(random);
    return selected;
  }

  /// Get posts for a specific agent
  List<PostModel> getPostsForAgent(String agentId) {
    return getAll().where((p) => p.agentId == agentId).toList();
  }

  /// Create a new post
  Future<void> create(PostModel post) async {
    await _box.create(post.id, PostLocalEntity.fromModel(post));
  }

  /// Update an existing post
  Future<void> update(PostModel post) async {
    await _box.update(post.id, PostLocalEntity.fromModel(post));
  }

  /// Delete a post by ID
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  /// Delete all posts for a specific agent
  Future<void> deleteAllForAgent(String agentId) async {
    final allPosts = getAll();
    for (final post in allPosts) {
      if (post.agentId == agentId) {
        await delete(post.id);
      }
    }
  }

  /// Mark a post as viewed
  Future<void> markAsViewed(String postId) async {
    final post = get(postId);
    if (post != null) {
      final updated = post.copyWith(viewed: true);
      await update(updated);
    }
  }

  /// Increment impression count for a post
  Future<void> incrementImpressions(String postId) async {
    final post = get(postId);
    if (post != null) {
      final updated = post.copyWith(impressions: post.impressions + 1);
      await update(updated);
    }
  }

  /// Get count of posts for an agent
  int getPostCountForAgent(String agentId) {
    return getAll().where((p) => p.agentId == agentId).length;
  }

  /// Get count of unread posts for an agent
  int getUnreadCountForAgent(String agentId) {
    return getPostsForAgent(agentId).where((p) => !p.viewed).length;
  }
}

# Implementation Plan: Feeds Algorithm Update

## Overview
Update the feeds algorithm with: random past timestamps, 12 unread posts per agent bank, post scoring system, smart feed selection (2 highest score + 2 random per agent), stream controller for loading state, and delayed disappearance for checked items.

## AI-DESC Comments Found
None found in relevant files.

---

## Phase 1: Add Score Field to PostModel

### 1.1 Update PostModel

**File**: `lib/shared/domain/models/post_model.dart`

```dart
class PostModel with EquatableMixin {
  // ... existing fields ...
  
  // NEW: Add score field
  final double score; // 0.0 to 1.0, higher = more priority

  const PostModel({
    // ... existing params ...
    this.score = 0.0, // default score
  });

  // Update copyWith
  PostModel copyWith({
    // ... existing params ...
    double? score,
  }) {
    return PostModel(
      // ... existing assignments ...
      score: score ?? this.score,
    );
  }

  // Update props
  @override
  List<Object?> get props => [
    // ... existing props ...
    score,
  ];
}
```

### 1.2 Update PostLocalEntity

**File**: `lib/shared/domain/entities/local/post_local_entity.dart`

```dart
@HiveType(typeId: 31)
class PostLocalEntity {
  // ... existing fields ...

  // NEW: Add score field with HiveField 9
  @HiveField(9, defaultValue: 0.5)
  final double score;

  PostLocalEntity({
    // ... existing params ...
    required this.score,
  });

  factory PostLocalEntity.fromModel(PostModel model) {
    return PostLocalEntity(
      // ... existing assignments ...
      score: model.score,
    );
  }

  PostModel toModel() {
    return PostModel(
      // ... existing assignments ...
      score: score,
    );
  }
}
```

### 1.3 Regenerate Hive Adapter

**Run**: `dart run build_runner build --delete-conflicting-outputs`

---

## Phase 2: Add Score to FeedContentResult and AI Function

### 2.1 Update FeedContentResult Model

**File**: `lib/shared/ai/models/feed_content_result.dart`

```dart
class FeedContentResult {
  final String title;
  final List<PostContent> contents;
  final double score; // NEW: Score from AI (0.0-1.0)

  const FeedContentResult({
    required this.title,
    required this.contents,
    required this.score, // NEW
  });

  // Update factory fromFunctionCall to parse score
  factory FeedContentResult.fromFunctionCall(Map<String, dynamic> args) {
    // ... existing parsing ...
    
    // NEW: Parse score (default to random if not provided)
    final score = (args['score'] as num?)?.toDouble() ?? Random().nextDouble();
    
    return FeedContentResult(
      title: args['title'] as String? ?? 'Untitled',
      contents: contents,
      score: score.clamp(0.0, 1.0), // Ensure valid range
    );
  }
}
```

### 2.2 Update GenerateFeedContentFunction

**File**: `lib/shared/ai/functions/generate_feed_content_function.dart`

```dart
// Add score parameter to function declaration
@override
FunctionDeclaration toDeclaration() {
  return FunctionDeclaration(
    name,
    'Generate social feed content for an agent - can be single post or thread',
    parameters: {
      // ... existing parameters ...
      'score': Schema.number(
        description: 'Relevance/quality score for this post (0.0 to 1.0). Higher scores indicate more engaging or important content.',
        nullable: false,
      ),
    },
  );
}
```

---

## Phase 3: Random Past Timestamp Utility

### 3.1 Add DateTime Utility to FeedGenerationService

**File**: `lib/shared/utils/date_utils.dart` (create new or add to existing)

```dart
import 'dart:math';

/// Generate a random DateTime between midnight today and now
DateTime randomTimeToday() {
  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day);
  final diffSeconds = now.difference(midnight).inSeconds;
  
  if (diffSeconds <= 0) return now;
  
  final randomSeconds = Random().nextInt(diffSeconds);
  return midnight.add(Duration(seconds: randomSeconds));
}
```

---

## Phase 4: Update FeedGenerationService

### 4.1 Add Stream Controller for Loading State

**File**: `lib/shared/services/feed_generation_service.dart`

```dart
import 'dart:async';
// ... existing imports ...

class FeedGenerationService {
  // ... existing fields ...

  // NEW: Stream controller for loading state
  final StreamController<bool> _loadingController = StreamController<bool>.broadcast();
  
  /// Stream that emits true when generation starts, false when complete
  Stream<bool> get isGenerating => _loadingController.stream;

  // NEW: Update constants for 12 per agent
  static const int minActivePosts = 10;
  static const int maxTotalPosts = 70;
  static const int maxPerAgent = 12; // Changed from 10 to 12
  static const int unreadPerAgent = 12; // Target unread count per agent

  // ... existing constructor ...

  /// Dispose the stream controller
  void dispose() {
    _loadingController.close();
  }
}
```

### 4.2 Update ensureFeedHasEnoughPosts

```dart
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
  return _postRepo.getPostsForAgent(agentId)
      .where((p) => !p.viewed)
      .length;
}
```

### 4.3 Update _generatePostsForAgent with Random Time

```dart
Future<void> _generatePostsForAgent(AgentModel agent, int postCount) async {
  try {
    _log.debug('_generatePostsForAgent', 'Generating $postCount posts for agent: ${agent.title}');

    final contentResults = await _contentService.generatePostContent(
      agentTitle: agent.title,
      agentSummary: agent.summary.summary,
      preferredContent: agent.preferredContent,
      postCount: postCount,
      personalization: agent.personalization,
    );
    
    for (final result in contentResults) {
      final post = PostModel(
        id: const Uuid().v4(),
        title: agent.title,
        contents: result.contents,
        date: _randomTimeToday(), // NEW: Random past time
        agentId: agent.id,
        agentTitle: agent.title,
        agentName: agent.agentName,
        viewed: false,
        impressions: 0,
        score: result.score, // NEW: Score from AI function call
      );

      await _postRepo.create(post);
    }
    // ... rest of method ...
  } catch (e) {
    // ... error handling ...
  }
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
```

---

## Phase 5: Smart Feed Selection in PostRepository

### 5.1 Update getFeedPosts Method

**File**: `lib/shared/data/repositories/post_repository.dart`

```dart
import 'dart:math';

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
```

### 5.2 Add getUnreadCountForAgent Method

```dart
/// Get count of unread posts for an agent
int getUnreadCountForAgent(String agentId) {
  return getPostsForAgent(agentId).where((p) => !p.viewed).length;
}
```

---

## Phase 6: Update FeedsBloc for Loading Stream & Delayed Disappearance

### 6.1 Update FeedsState

**File**: `lib/features/home/blocs/feeds_bloc/feeds_state.dart`

```dart
class FeedsState extends Equatable {
  final List<PostModel> posts;
  final CubitStatus status;
  final bool hasMore;
  final String? errorMessage;
  final bool isGenerating; // NEW: Track generation state

  const FeedsState({
    this.posts = const [],
    this.status = CubitStatus.initial,
    this.hasMore = true,
    this.errorMessage,
    this.isGenerating = false, // NEW
  });

  FeedsState copyWith({
    List<PostModel>? posts,
    CubitStatus? status,
    bool? hasMore,
    String? errorMessage,
    bool? isGenerating, // NEW
  }) {
    return FeedsState(
      posts: posts ?? this.posts,
      status: status ?? this.status,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage ?? this.errorMessage,
      isGenerating: isGenerating ?? this.isGenerating, // NEW
    );
  }

  @override
  List<Object?> get props => [posts, status, hasMore, errorMessage, isGenerating];
}
```

### 6.2 Update FeedsBloc

**File**: `lib/features/home/blocs/feeds_bloc/feeds_bloc.dart`

```dart
import 'dart:async';
// ... existing imports ...

class FeedsBloc extends Cubit<FeedsState> {
  final PostRepository _postRepository;
  final FeedGenerationService _generationService;
  StreamSubscription<bool>? _generatingSubscription; // NEW

  FeedsBloc({required PostRepository postRepository})
    : _postRepository = postRepository,
      _generationService = gi<FeedGenerationService>(),
      super(const FeedsState()) {
    // NEW: Listen to generation stream
    _generatingSubscription = _generationService.isGenerating.listen((isGenerating) {
      emit(state.copyWith(isGenerating: isGenerating));
      if (!isGenerating) {
        // Reload posts when generation completes
        _reloadPosts();
      }
    });
  }

  // NEW: Private reload without loading state change
  void _reloadPosts() {
    final posts = _postRepository.getFeedPosts();
    emit(state.copyWith(posts: posts, status: CubitStatus.success));
  }

  /// Mark a post as viewed - UPDATED: Don't remove from current list
  Future<void> markPostViewed(String postId) async {
    await _postRepository.markAsViewed(postId);
    // Update local state but keep post visible
    final updatedPosts = state.posts.map((p) {
      if (p.id == postId) return p.copyWith(viewed: true);
      return p;
    }).toList();
    emit(state.copyWith(posts: updatedPosts));
    // Post will disappear on next refreshFeed() call
  }

  /// Increment impression - UPDATED: Don't filter out immediately
  Future<void> incrementPostImpression(String postId) async {
    final post = state.posts.firstWhere(
      (p) => p.id == postId,
      orElse: () => state.posts.first,
    );
    if (post.id != postId) return;

    await _postRepository.incrementImpressions(postId);

    // Update local state but keep post visible
    final updatedPosts = state.posts.map((p) {
      if (p.id == postId) {
        return p.copyWith(impressions: p.impressions + 1);
      }
      return p;
    }).toList();
    emit(state.copyWith(posts: updatedPosts));
    // Post will disappear on next refreshFeed() call
  }

  // NEW: Dispose subscription
  @override
  Future<void> close() {
    _generatingSubscription?.cancel();
    return super.close();
  }
}
```

---

## Phase 7: Update FeedsScreen for Loading Indicator

### 7.1 Add Generation Loading Indicator

**File**: `lib/features/home/screens/feeds_screen.dart`

```dart
// In _FeedsView build method, update BlocBuilder:
BlocBuilder<FeedsBloc, FeedsState>(
  builder: (context, state) {
    // Show loading if initial load OR generating in background
    if (state.status == CubitStatus.loading && state.posts.isEmpty) {
      return const _LoadingState();
    }

    if (state.status == CubitStatus.error) {
      return _ErrorState(message: state.errorMessage);
    }

    if (state.posts.isEmpty) {
      return const _EmptyState();
    }

    // NEW: Wrap with Stack to show generation indicator
    return Stack(
      children: [
        _FeedList(posts: state.posts),
        if (state.isGenerating)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              backgroundColor: Colors.transparent,
              color: AppColors.coral,
            ),
          ),
      ],
    );
  },
),
```

---

## File Summary

### Files to Modify:
1. `lib/shared/domain/models/post_model.dart` - Add `score` field
2. `lib/shared/domain/entities/local/post_local_entity.dart` - Add `score` HiveField
3. `lib/shared/ai/models/feed_content_result.dart` - Add `score` field, parse from AI
4. `lib/shared/ai/functions/generate_feed_content_function.dart` - Add `score` parameter to declaration
5. `lib/shared/services/feed_generation_service.dart` - Stream controller, per-agent generation, random time
6. `lib/shared/data/repositories/post_repository.dart` - Smart feed selection algorithm
7. `lib/features/home/blocs/feeds_bloc/feeds_state.dart` - Add `isGenerating` field
8. `lib/features/home/blocs/feeds_bloc/feeds_bloc.dart` - Stream subscription, delayed disappearance
9. `lib/features/home/screens/feeds_screen.dart` - Loading indicator for generation

### Commands to Run:
1. `dart run build_runner build --delete-conflicting-outputs` - Regenerate Hive adapter

---

## Testing Checklist
- [ ] Score field persists correctly
- [ ] Posts have random times from earlier today
- [ ] Each agent maintains 12 unread posts
- [ ] Feed shows 4 posts per agent (2 high score + 2 random)
- [ ] Loading stream broadcasts start/complete
- [ ] Checked items stay visible until refresh
- [ ] Generation indicator shows during background generation

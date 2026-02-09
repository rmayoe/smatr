# Implementation Plan: Social Feed Page

## Overview
Transform the feeds page from a scheduled task list into a social media-style feed (like Twitter/Threads) where agents generate posts independently. Posts are randomized (NOT sorted by date), and filtered based on view/impression tracking.

## Key Changes
- Replace `TodaysBloc` with `FeedsBloc`
- Rename `PractaeModel` to `PostModel` with new fields (`viewed`, `impressions`, thread fields)
- Create new `PostCard` widget with social media styling
- Implement randomized feed with filtering logic
- Track views and impressions for post visibility

---

## Phase 1: Model Updates

### 1.1 Update PostModel (rename from PractaeModel)

**File**: `lib/features/home/models/post_model.dart` (rename from practae_model.dart)

```dart
/// Represents a single piece of content within a thread
class PostContent {
  final String text;
  final int index;  // Position in thread (0, 1, 2...)
  
  const PostContent({
    required this.text,
    required this.index,
  });
  
  // ... fromJson, toJson
}

class PostModel {
  final String id;
  final String title;
  final List<PostContent> contents;  // Thread content - like Twitter threads
  final DateTime date;
  final String agentId;
  final String agentTitle;
  
  // New fields
  final bool viewed;           // Has user opened this post
  final int impressions;       // Times shown in feed
  
  // ... constructor, copyWith, fromJson, toJson
  
  /// Returns true if post should be shown in feed
  bool get shouldShowInFeed => !viewed || impressions < 2;
  
  /// Returns true if this post is a thread (multiple content pieces)
  bool get isThread => contents.length > 1;
  
  /// Get preview text (first content piece)
  String get previewText => contents.isNotEmpty ? contents.first.text : '';
  
  /// Total number of content pieces in thread
  int get threadLength => contents.length;
}
```

### 1.2 Update Local Entity

**File**: `lib/features/home/models/practae_local_entity.dart` → `post_local_entity.dart`

```dart
@HiveType(typeId: ...)
class PostContentEntity extends HiveObject {
  @HiveField(0)
  String text;
  
  @HiveField(1)
  int index;
}

@HiveType(typeId: ...)
class PostLocalEntity extends HiveObject {
  // ... existing fields (id, title, date, agentId, agentTitle)
  
  @HiveField(...)
  List<PostContentEntity> contents;  // Thread content list
  
  @HiveField(...)
  bool viewed;
  
  @HiveField(...)
  int impressions;
}
```

---

## Phase 2: Repository Updates

### 2.1 Update PostRepository (rename from PractaeRepository)

**File**: `lib/features/home/repositories/post_repository.dart`

```dart
class PostRepository {
  // ... existing dependencies
  
  /// Get posts filtered for feed display (randomized)
  Future<List<PostModel>> getFeedPosts() async {
    final allPosts = await _getAllActivePosts();
    final filtered = allPosts.where((p) => p.shouldShowInFeed).toList();
    filtered.shuffle(); // Randomize
    return filtered;
  }
  
  /// Mark post as viewed
  Future<void> markAsViewed(String postId) async {
    // Update local storage with viewed = true
    ...
  }
  
  /// Increment impression count
  Future<void> incrementImpressions(String postId) async {
    // Update local storage with impressions++
    ...
  }
  
  /// Get posts for pagination
  Future<List<PostModel>> getFeedPostsPaginated({
    required int offset,
    required int limit,
  }) async {
    ...
  }
}
```

---

## Phase 3: BLoC Implementation (Cubit Pattern)

### 3.1 Create FeedsState

**File**: `lib/features/home/blocs/feeds_bloc/feeds_state.dart`

```dart
enum FeedsStatus { initial, loading, success, error }

class FeedsState extends Equatable {
  final List<PostModel> posts;
  final FeedsStatus status;
  final bool hasMore;
  final String? errorMessage;
  
  const FeedsState({
    this.posts = const [],
    this.status = FeedsStatus.initial,
    this.hasMore = true,
    this.errorMessage,
  });
  
  FeedsState copyWith({...});
  
  @override
  List<Object?> get props => [posts, status, hasMore, errorMessage];
}
```

### 3.2 Create FeedsBloc (Cubit Pattern)

**File**: `lib/features/home/blocs/feeds_bloc/feeds_bloc.dart`

```dart
class FeedsBloc extends Cubit<FeedsState> {
  final PostRepository _postRepository;
  
  FeedsBloc({required PostRepository postRepository})
      : _postRepository = postRepository,
        super(const FeedsState());
  
  Future<void> loadFeed() async {
    emit(state.copyWith(status: FeedsStatus.loading));
    try {
      final posts = await _postRepository.getFeedPosts();
      emit(state.copyWith(
        posts: posts,
        status: FeedsStatus.success,
        hasMore: posts.length >= 20,
      ));
    } catch (e) {
      emit(state.copyWith(status: FeedsStatus.error, errorMessage: e.toString()));
    }
  }
  
  Future<void> refreshFeed() async {
    // Re-fetch and re-randomize posts
    emit(state.copyWith(status: FeedsStatus.loading));
    try {
      final posts = await _postRepository.getFeedPosts();
      emit(state.copyWith(
        posts: posts,
        status: FeedsStatus.success,
      ));
    } catch (e) {
      emit(state.copyWith(status: FeedsStatus.error, errorMessage: e.toString()));
    }
  }
  
  Future<void> loadMorePosts() async {
    if (!state.hasMore) return;
    // Load next page of posts
    ...
  }
  
  Future<void> markPostViewed(String postId) async {
    await _postRepository.markAsViewed(postId);
    // Update local state
    final updatedPosts = state.posts.map((p) {
      if (p.id == postId) return p.copyWith(viewed: true);
      return p;
    }).toList();
    emit(state.copyWith(posts: updatedPosts));
  }
  
  Future<void> incrementPostImpression(String postId) async {
    await _postRepository.incrementImpressions(postId);
    // Update local state, filter out if needed
    final updatedPosts = state.posts.map((p) {
      if (p.id == postId) {
        final updated = p.copyWith(impressions: p.impressions + 1);
        return updated;
      }
      return p;
    }).where((p) => p.shouldShowInFeed).toList();
    emit(state.copyWith(posts: updatedPosts));
  }
}
```

---

## Phase 4: Widget Implementation

### 4.1 Create PostCard Widget

**File**: `lib/features/home/widgets/post_card.dart`

Following `demo_new_home.dart` design pattern:

```dart
class PostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback onTap;
  final VoidCallback onVisible;
  
  const PostCard({
    required this.post,
    required this.onTap,
    required this.onVisible,
    super.key,
  });
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.dark200.withOpacity(0.1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Agent Avatar (37x37, rounded 12px)
            _AgentAvatar(agentTitle: post.agentTitle),
            const SizedBox(width: 12),
            
            // Content Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Agent name + time
                  _PostHeader(
                    agentTitle: post.agentTitle,
                    date: post.date,
                  ),
                  const SizedBox(height: 8),
                  
                  // Post title
                  Text(
                    post.title,
                    style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  
                  // Content preview (first thread piece, 3 lines max)
                  Text(
                    post.previewText,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.bodySmall().copyWith(color: AppColors.dark200),
                  ),
                  
                  // Thread indicator: "1/3" format (showing first of total)
                  if (post.isThread) ...[
                    const SizedBox(height: 8),
                    _ThreadIndicator(
                      current: 1,  // Always 1 on feed card (first content shown)
                      total: post.threadLength,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgentAvatar extends StatelessWidget {
  // 37x37 container, rounded 12px, gray placeholder
  // First letter of agent title
  ...
}

class _PostHeader extends StatelessWidget {
  // Row: Agent name (bold) + "2h ago" text
  ...
}
```

### 4.2 Create ThreadIndicator Widget

**File**: `lib/features/home/widgets/thread_indicator.dart`

```dart
class ThreadIndicator extends StatelessWidget {
  final int current;
  final int total;
  
  const ThreadIndicator({
    required this.current,
    required this.total,
    super.key,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.dark200.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$current/$total',
        style: AppFonts.caption().copyWith(color: AppColors.dark200),
      ),
    );
  }
}
```

### 4.3 Create ThreadScreen (Full Thread View)

**File**: `lib/features/home/screens/thread_screen.dart`

```dart
/// Displays full thread content when post card is tapped
class ThreadScreen extends StatefulWidget {
  final PostModel post;
  
  const ThreadScreen({required this.post, super.key});
  
  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  late PageController _pageController;
  int _currentIndex = 0;
  
  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }
  
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button, agent info, thread indicator
            _ThreadHeader(
              post: widget.post,
              current: _currentIndex + 1,
              total: widget.post.threadLength,
              onBack: () => context.pop(),
            ),
            
            // Thread content - swipeable pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.post.contents.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  final content = widget.post.contents[index];
                  return _ThreadContentPage(
                    content: content,
                    isFirst: index == 0,
                    isLast: index == widget.post.contents.length - 1,
                  );
                },
              ),
            ),
            
            // Bottom navigation dots or progress indicator
            if (widget.post.isThread)
              _ThreadProgress(
                current: _currentIndex,
                total: widget.post.threadLength,
                onDotTap: (index) {
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ThreadHeader extends StatelessWidget {
  final PostModel post;
  final int current;
  final int total;
  final VoidCallback onBack;
  
  // Back button, agent avatar + name, thread indicator "1/3"
  ...
}

class _ThreadContentPage extends StatelessWidget {
  final PostContent content;
  final bool isFirst;
  final bool isLast;
  
  // Single thread content displayed full screen
  // Scrollable if content is long
  ...
}

class _ThreadProgress extends StatelessWidget {
  final int current;
  final int total;
  final Function(int) onDotTap;
  
  // Dots indicator showing current position in thread
  // Tappable to jump to specific content
  ...
}
```

---

## Phase 5: Screen Updates

### 5.1 Update FeedsScreen

**File**: `lib/features/home/screens/feeds_screen.dart`

```dart
class FeedsScreen extends StatelessWidget {
  const FeedsScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FeedsBloc(
        postRepository: context.read<PostRepository>(),
      )..loadFeed(),
      child: const _FeedsView(),
    );
  }
}

class _FeedsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header: "Feed" title + filter icon
            _FeedsHeader(),
            
            // Feed content
            Expanded(
              child: BlocBuilder<FeedsBloc, FeedsState>(
                builder: (context, state) {
                  if (state.status == FeedsStatus.loading && state.posts.isEmpty) {
                    return const _LoadingState();
                  }
                  
                  if (state.status == FeedsStatus.error) {
                    return _ErrorState(message: state.errorMessage);
                  }
                  
                  if (state.posts.isEmpty) {
                    return const _EmptyState();
                  }
                  
                  return _FeedList(posts: state.posts);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedsHeader extends StatelessWidget {
  // "Feed" title left, filter icon right (for future)
  ...
}

class _FeedList extends StatelessWidget {
  final List<PostModel> posts;
  
  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.coral,
      onRefresh: () async {
        await context.read<FeedsBloc>().refreshFeed();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: VisibilityDetector(
              key: Key(post.id),
              onVisibilityChanged: (info) {
                if (info.visibleFraction > 0.5) {
                  context.read<FeedsBloc>().incrementPostImpression(post.id);
                }
              },
              child: PostCard(
                post: post,
                onTap: () {
                  context.read<FeedsBloc>().markPostViewed(post.id);
                  // Navigate to thread screen to show full thread
                  context.push(AppRoute.thread, extra: post);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  // Icon: stacked papers/feed icon
  // Title: "Your feed is empty"
  // Subtitle: "Create an agent to start seeing posts"
  // Action button: Navigate to Agents tab
  ...
}

class _LoadingState extends StatelessWidget {
  // Shimmer or loading indicator
  ...
}
```

---

## Phase 6: Migration & Cleanup

### 6.1 Update Imports and References

- Update all imports from `practae_model.dart` to `post_model.dart`
- Update all imports from `practae_repository.dart` to `post_repository.dart`
- Update `TodaysBloc` references to `FeedsBloc`
- Update DI registration in `di.dart`

### 6.2 Add VisibilityDetector Package

**File**: `pubspec.yaml`

```yaml
dependencies:
  visibility_detector: ^0.4.0+2
```

### 6.3 Files to Remove/Archive

- Remove schedule-based filtering logic in old `TodaysBloc`
- Remove `TodaySection` widget (replace with `_FeedList`)
- Remove time-based section headers
- Remove duration/time display from cards

---

## File Summary

### Files to Create
1. `lib/features/home/blocs/feeds_bloc/feeds_bloc.dart`
2. `lib/features/home/blocs/feeds_bloc/feeds_state.dart`
3. `lib/features/home/widgets/post_card.dart`
4. `lib/features/home/widgets/thread_indicator.dart`
5. `lib/features/home/screens/thread_screen.dart`
6. `lib/features/home/models/post_content.dart`

### Files to Update
1. `lib/features/home/models/practae_model.dart` → rename + add fields
2. `lib/features/home/models/practae_local_entity.dart` → add fields
3. `lib/features/home/repositories/practae_repository.dart` → add methods
4. `lib/features/home/screens/feeds_screen.dart` → replace with FeedsBloc UI
5. `lib/di.dart` → update registrations
6. `pubspec.yaml` → add visibility_detector

### Files to Remove/Deprecate
1. `lib/features/home/blocs/todays_bloc/` (entire folder)
2. `lib/features/home/widgets/today_section.dart`

---

## Implementation Order

1. **Phase 1**: Model updates (PostModel, PostLocalEntity)
2. **Phase 2**: Repository updates (add filtering/tracking methods)
3. **Phase 3**: BLoC implementation (FeedsBloc, events, state)
4. **Phase 4**: Widget implementation (PostCard, ThreadIndicator)
5. **Phase 5**: Screen updates (FeedsScreen)
6. **Phase 6**: Migration, imports, cleanup

---

## Notes

- Use `visibility_detector` package for impression tracking
- Keep randomized order stable during session (only re-shuffle on refresh)
- Filter logic: show if `viewed == false OR impressions < 2`
- **Thread = single post with `List<PostContent>`** (like Twitter threads)
- **Feed card shows first content + "1/3" indicator** (current/total format)
- **Tapping card → navigates to `ThreadScreen`** with swipeable pages for full thread
- Thread screen has PageView for swiping between content pieces
- Header shows current position "2/5" as user swipes
- Bottom dots indicator for quick navigation between thread pieces
- Pull-to-refresh uses coral accent color
- Empty state guides users to create agents
- Agents generate content that may be split into multiple `PostContent` items if long
- Add `AppRoute.thread` route for thread screen navigation

# Post Interactions Feature

## Overview
Add like, comment, and bookmark interaction capabilities to posts. Users should be able to:
- **Like** a post (toggle on/off)
- **Comment** on a post (add, view comments)
- **Bookmark** a post (toggle on/off for saving)

## Data Structure (Hybrid Approach)

Embed counts + user state in `PostModel` for fast UI rendering, with separate `PostCommentModel` for comment content.

```dart
// PostModel additions (for fast UI)
final int likeCount;
final bool isLikedByUser;
final int commentCount;
final bool isBookmarkedByUser;

// Separate model for comments
class PostCommentModel {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final String text;
  final DateTime createdAt;
}
```

**Why Hybrid?**
- Fast UI rendering - counts on post, no extra queries
- Scalable comments - separate model allows threading later
- Clean separation - interactions repository handles logic
- Optimistic updates - UI updates immediately

---

## Implementation Plan

### Files to Create

1. **`lib/shared/domain/models/post_comment_model.dart`** - Comment data model
2. **`lib/shared/domain/entities/local/post_comment_local_entity.dart`** - Hive entity for comments
3. **`lib/shared/data/repositories/post_interaction_repository.dart`** - Repository for interactions
4. **`lib/features/home/cubit/post_interaction_cubit.dart`** - State management for interactions
5. **`lib/features/home/widgets/comment_sheet.dart`** - Bottom sheet for viewing/adding comments

### Files to Modify

1. **`lib/shared/domain/models/post_model.dart`** - Add interaction fields
2. **`lib/shared/domain/entities/local/post_local_entity.dart`** - Add Hive fields for interactions
3. **`lib/features/home/widgets/post_card.dart`** - Make action buttons functional
4. **`lib/shared/data/repositories/post_repository.dart`** - Add interaction methods

---

## Pseudo Code

### 1. Update PostModel (`lib/shared/domain/models/post_model.dart`)

```dart
class PostModel with EquatableMixin {
  // ... existing fields ...
  
  // NEW: Interaction fields
  final int likeCount;
  final bool isLikedByUser;
  final int commentCount;
  final bool isBookmarkedByUser;

  const PostModel({
    // ... existing params ...
    this.likeCount = 0,
    this.isLikedByUser = false,
    this.commentCount = 0,
    this.isBookmarkedByUser = false,
  });

  PostModel copyWith({
    // ... existing params ...
    int? likeCount,
    bool? isLikedByUser,
    int? commentCount,
    bool? isBookmarkedByUser,
  }) {
    return PostModel(
      // ... existing assignments ...
      likeCount: likeCount ?? this.likeCount,
      isLikedByUser: isLikedByUser ?? this.isLikedByUser,
      commentCount: commentCount ?? this.commentCount,
      isBookmarkedByUser: isBookmarkedByUser ?? this.isBookmarkedByUser,
    );
  }

  @override
  List<Object?> get props => [
    // ... existing props ...
    likeCount,
    isLikedByUser,
    commentCount,
    isBookmarkedByUser,
  ];
}
```

### 2. Update PostLocalEntity (`lib/shared/domain/entities/local/post_local_entity.dart`)

```dart
@HiveType(typeId: 31)
class PostLocalEntity {
  // ... existing fields ...

  // NEW: Nullable for backward compatibility with existing data
  @HiveField(10)
  final int? likeCount;

  @HiveField(11)
  final bool? isLikedByUser;

  @HiveField(12)
  final int? commentCount;

  @HiveField(13)
  final bool? isBookmarkedByUser;

  // In toModel(), provide defaults for null values:
  PostModel toModel() {
    return PostModel(
      // ... existing fields ...
      likeCount: likeCount ?? 0,
      isLikedByUser: isLikedByUser ?? false,
      commentCount: commentCount ?? 0,
      isBookmarkedByUser: isBookmarkedByUser ?? false,
    );
  }
}
```

### 3. Create PostCommentModel (`lib/shared/domain/models/post_comment_model.dart`)

```dart
import 'package:equatable/equatable.dart';

class PostCommentModel with EquatableMixin {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final String text;
  final DateTime createdAt;

  const PostCommentModel({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    required this.text,
    required this.createdAt,
  });

  // copyWith, props...
}
```

### 4. Create PostCommentLocalEntity (`lib/shared/domain/entities/local/post_comment_local_entity.dart`)

```dart
@HiveType(typeId: 32)
class PostCommentLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String postId;

  @HiveField(2)
  final String userId;

  @HiveField(3)
  final String userName;

  @HiveField(4)
  final String text;

  @HiveField(5)
  final DateTime createdAt;

  // constructor, fromModel, toModel...
}
```

### 5. Create PostInteractionRepository (`lib/shared/data/repositories/post_interaction_repository.dart`)

```dart
class PostInteractionRepository {
  final DatastoreBox<PostCommentLocalEntity> _commentsBox;
  final PostRepository _postRepository;

  // Toggle like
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

  // Toggle bookmark
  Future<PostModel> toggleBookmark(String postId) async {
    final post = _postRepository.get(postId);
    if (post == null) throw Exception('Post not found');
    
    final updated = post.copyWith(
      isBookmarkedByUser: !post.isBookmarkedByUser,
    );
    await _postRepository.update(updated);
    return updated;
  }

  // Add comment
  Future<PostModel> addComment(String postId, String text) async {
    final comment = PostCommentModel(...);
    await _commentsBox.create(comment.id, PostCommentLocalEntity.fromModel(comment));
    
    final post = _postRepository.get(postId);
    final updated = post!.copyWith(commentCount: post.commentCount + 1);
    await _postRepository.update(updated);
    return updated;
  }

  // Get comments for post
  List<PostCommentModel> getComments(String postId) {
    return _commentsBox.getAll()
        .where((c) => c.postId == postId)
        .map((c) => c.toModel())
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Get bookmarked posts
  List<PostModel> getBookmarkedPosts() {
    return _postRepository.getAll()
        .where((p) => p.isBookmarkedByUser)
        .toList();
  }
}
```

### 6. Create PostInteractionCubit (`lib/features/home/cubit/post_interaction_cubit.dart`)

```dart
class PostInteractionState extends Equatable {
  final Map<String, PostModel> posts; // postId -> PostModel with interaction state
  final Map<String, List<PostCommentModel>> comments; // postId -> comments
  final bool isLoading;
  final String? error;
  
  // ...
}

class PostInteractionCubit extends Cubit<PostInteractionState> {
  final PostInteractionRepository _repository;

  Future<void> toggleLike(String postId) async {
    // Optimistic update, then persist
  }

  Future<void> toggleBookmark(String postId) async {
    // Optimistic update, then persist
  }

  Future<void> loadComments(String postId) async {
    // Load comments for bottom sheet
  }

  Future<void> addComment(String postId, String text) async {
    // Add comment, update count
  }
}
```

### 7. Update PostCard (`lib/features/home/widgets/post_card.dart`)

```dart
class PostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback onTap;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onBookmark;

  const PostCard({
    required this.post,
    required this.onTap,
    required this.onLike,
    required this.onComment,
    required this.onBookmark,
    super.key,
  });

  // Pass callbacks to _ActionButtons
}

class _ActionButtons extends StatelessWidget {
  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ActionButton(
          icon: post.isLikedByUser ? AppImages.likeFilled : AppImages.like,
          label: post.likeCount > 0 ? '${post.likeCount}' : null,
          onTap: onLike,
          isActive: post.isLikedByUser,
          activeColor: AppColors.coral, // Red/coral for liked
        ),
        const SizedBox(width: 24),
        _ActionButton(
          icon: AppImages.comments,
          label: post.commentCount > 0 ? '${post.commentCount}' : null,
          onTap: onComment,
        ),
        const Spacer(),
        _ActionButton(
          icon: post.isBookmarkedByUser ? AppImages.bookmarkFilled : AppImages.bookmark,
          onTap: onBookmark,
          isActive: post.isBookmarkedByUser,
          activeColor: AppColors.green, // Green for bookmarked
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String icon;
  final String? label;
  final VoidCallback onTap;
  final bool isActive;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? (activeColor ?? AppColors.coral) : Colors.grey.shade700;
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(icon, colorFilter: ColorFilter.mode(color, BlendMode.srcIn)),
          if (label != null) ...[
            const SizedBox(width: 6),
            Text(label!, style: AppFonts.bodySmall(color: color).copyWith(fontWeight: FontWeight.w500)),
          ],
        ],
      ),
    );
  }
}
```

### 8. Update FeedsScreen (`lib/features/home/screens/feeds_screen.dart`)

```dart
class _FeedList extends StatelessWidget {
  final List<PostModel> posts;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return PostCard(
          post: post,
          onTap: () {
            context.read<FeedsBloc>().markPostViewed(post.id);
            context.push(AppRoute.thread.route(), extra: post);
          },
          onLike: () {
            context.read<PostInteractionCubit>().toggleLike(post.id);
          },
          onComment: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => BlocProvider.value(
                value: context.read<PostInteractionCubit>(),
                child: CommentSheet(postId: post.id),
              ),
            );
          },
          onBookmark: () {
            context.read<PostInteractionCubit>().toggleBookmark(post.id);
          },
        );
      },
    );
  }
}
```

### 9. Provide PostInteractionCubit in Widget Tree

Update `lib/features/home/screens/feeds_screen.dart` or parent widget:
```dart
// Wrap feed screen with PostInteractionCubit
BlocProvider(
  create: (_) => PostInteractionCubit(gi<PostInteractionRepository>()),
  child: FeedsScreen(),
)
```

### 10. Create CommentSheet (`lib/features/home/widgets/comment_sheet.dart`)

```dart
class CommentSheet extends StatefulWidget {
  final String postId;

  const CommentSheet({required this.postId, super.key});

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final _controller = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    context.read<PostInteractionCubit>().loadComments(widget.postId);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostInteractionCubit, PostInteractionState>(
      builder: (context, state) {
        final comments = state.comments[widget.postId] ?? [];
        
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Drag handle
              _DragHandle(),
              
              // Header
              _CommentHeader(count: comments.length),
              
              // Comments list
              Expanded(
                child: comments.isEmpty
                    ? _EmptyComments()
                    : ListView.builder(
                        itemCount: comments.length,
                        itemBuilder: (context, index) => _CommentItem(comment: comments[index]),
                      ),
              ),
              
              // Input field
              _CommentInput(
                controller: _controller,
                onSend: () {
                  final text = _controller.text.trim();
                  if (text.isNotEmpty) {
                    context.read<PostInteractionCubit>().addComment(widget.postId, text);
                    _controller.clear();
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DragHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _CommentHeader extends StatelessWidget {
  final int count;

  const _CommentHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text('Comments', style: AppFonts.titleSmall()),
          const SizedBox(width: 8),
          Text('($count)', style: AppFonts.bodySmall(color: AppColors.text02)),
        ],
      ),
    );
  }
}

class _CommentItem extends StatelessWidget {
  final PostCommentModel comment;

  const _CommentItem({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            radius: 16,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=${comment.userId}'),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(comment.userName, style: AppFonts.bodySmall().copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Text(_formatTimeAgo(comment.createdAt), style: AppFonts.caption(color: AppColors.text02)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(comment.text, style: AppFonts.bodySmall(color: AppColors.text01)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime date) {
    // ... same as in PostCard
  }
}

class _EmptyComments extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('No comments yet', style: AppFonts.bodyMedium(color: AppColors.text02)),
          Text('Be the first to comment!', style: AppFonts.caption(color: AppColors.text03)),
        ],
      ),
    );
  }
}

class _CommentInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _CommentInput({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Add a comment...',
                hintStyle: AppFonts.bodySmall(color: AppColors.text03),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onSend,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.coral,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## Files Summary

### Files to Create (5)
| File | Purpose |
|------|---------|
| `lib/shared/domain/models/post_comment_model.dart` | Comment data model |
| `lib/shared/domain/entities/local/post_comment_local_entity.dart` | Hive storage for comments |
| `lib/shared/data/repositories/post_interaction_repository.dart` | Like/comment/bookmark logic |
| `lib/features/home/cubit/post_interaction_cubit.dart` | State management |
| `lib/features/home/widgets/comment_sheet.dart` | Comment bottom sheet UI |

### Files to Modify (4)
| File | Changes |
|------|---------|
| `lib/shared/domain/models/post_model.dart` | Add 4 interaction fields |
| `lib/shared/domain/entities/local/post_local_entity.dart` | Add HiveFields 10-13 (nullable) |
| `lib/features/home/widgets/post_card.dart` | Add callbacks, update `_ActionButtons` |
| `lib/features/home/screens/feeds_screen.dart` | Wire up interaction callbacks |

### Assets Needed
- `AppImages.likeFilled` - filled heart icon (if not exists)
- `AppImages.bookmarkFilled` - filled bookmark icon (if not exists)

---

## Expected Behavior

### Like
- Tap like → toggles filled/unfilled heart icon
- Heart turns coral when liked
- Count updates immediately (optimistic)
- Persists to local storage

### Comment
- Tap comment → opens bottom sheet (70% screen height)
- Shows existing comments (newest first)
- Empty state if no comments
- Input at bottom with send button
- Adding comment updates count on PostCard instantly

### Bookmark
- Tap bookmark → toggles filled/unfilled icon
- Bookmark turns green when saved
- Persists to local storage
- Bookmarked posts accessible via separate view (future)

---

## Edge Cases
- Empty comment text → disable send button
- Very long comments → wrap text naturally
- Rapid tapping → handled by optimistic updates
- No comments yet → show empty state message
- Keyboard open → input field moves above keyboard

---

## Required Hive Regeneration
After modifying entities, run:
```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Next Steps After Implementation
1. Add bookmarks screen/tab
2. Add comment reply threading
3. Add user mentions in comments
4. Sync with backend (if applicable)

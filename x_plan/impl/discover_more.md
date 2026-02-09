# Implementation Plan: Discover More Feature

## Overview
Add AI-generated "Discover More" questions to each post. Questions are generated **at the same time as the post content** (during feed generation), stored with the post, and displayed in the thread screen. This eliminates loading states when viewing threads.

## Feature Description
- Each post has 0-5 AI-generated curiosity-sparking questions
- Questions are generated with the post (not on thread open)
- Questions are stored in `PostModel.discoverMoreQuestions`
- Questions are short and concise (max ~50 characters)
- Thread screen reads questions from the post - no loading needed
- If no questions exist, the section is hidden

## Architecture
- **Model Update**: Add `discoverMoreQuestions` field to `PostModel` and `PostLocalEntity`
- **Function Update**: Add `discoverMore` parameter to `GenerateFeedContentFunction`
- **Result Update**: Add `discoverMoreQuestions` to `FeedContentResult`
- **UI Update**: Thread screen reads questions from post model

---

## Phase 1: Update PostModel

### 1.1 Add discoverMoreQuestions field

**File**: `lib/shared/domain/models/post_model.dart`

```dart
// Add field to PostModel class
final List<String> discoverMoreQuestions;

// Update constructor
const PostModel({
  // ... existing fields
  this.discoverMoreQuestions = const [],
});

// Update copyWith
List<String>? discoverMoreQuestions,
// ... in return
discoverMoreQuestions: discoverMoreQuestions ?? this.discoverMoreQuestions,

// Update props
discoverMoreQuestions,
```

---

## Phase 2: Update PostLocalEntity

### 2.1 Add HiveField for discoverMoreQuestions (nullable for backward compatibility)

**File**: `lib/shared/domain/entities/local/post_local_entity.dart`

```dart
// Add new HiveField (next available is 17) - nullable for backward compatibility
@HiveField(17)
final List<String>? discoverMoreQuestions;

// Update constructor
this.discoverMoreQuestions,

// Update fromModel
discoverMoreQuestions: model.discoverMoreQuestions.isEmpty ? null : model.discoverMoreQuestions,

// Update toModel
discoverMoreQuestions: discoverMoreQuestions ?? const [],
```

### 2.2 Run build_runner to regenerate .g.dart

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Phase 3: Update GenerateFeedContentFunction

### 3.1 Add discoverMore parameter

**File**: `lib/shared/ai/functions/generate_feed_content_function.dart`

```dart
// Add to parameters map in toDeclaration():
'discoverMore': Schema.array(
  description:
      'List of discover more questions per post. Each inner list contains 0-5 short curiosity-sparking questions for that post. Must have same length as contents array.',
  items: Schema.array(
    description: '0-5 short questions to spark curiosity about this post topic',
    items: Schema.string(
      description: 'A short curiosity question (max 50 chars, e.g., "Why do startups fail?")',
    ),
  ),
),
```

---

## Phase 4: Update FeedContentResult

### 4.1 Add discoverMoreQuestions field

**File**: `lib/shared/ai/models/feed_content_result.dart`

```dart
class FeedContentResult {
  final List<PostContent> contents;
  final double score;
  final List<String> discoverMoreQuestions; // NEW

  const FeedContentResult({
    required this.contents,
    required this.score,
    this.discoverMoreQuestions = const [], // NEW
  });

  // Update parseAllFromFunctionResponse:
  static List<FeedContentResult> parseAllFromFunctionResponse(Map<String, Object?> args) {
    final rawContents = args['contents'] as List<dynamic>? ?? [];
    final rawScores = args['scores'] as List<dynamic>? ?? [];
    final rawDiscoverMore = args['discoverMore'] as List<dynamic>? ?? []; // NEW
    final results = <FeedContentResult>[];
    final random = Random();

    for (int postIndex = 0; postIndex < rawContents.length; postIndex++) {
      final postContent = rawContents[postIndex];
      final threadItems = postContent as List<dynamic>? ?? [];
      final contents = <PostContent>[];

      for (int i = 0; i < threadItems.length; i++) {
        final text = threadItems[i].toString();
        if (text.isNotEmpty) {
          contents.add(PostContent(text: text, index: i));
        }
      }

      if (contents.isNotEmpty) {
        final score = postIndex < rawScores.length
            ? (rawScores[postIndex] as num).toDouble().clamp(0.0, 1.0)
            : random.nextDouble();

        // Parse discover more questions for this post
        final discoverQuestions = <String>[];
        if (postIndex < rawDiscoverMore.length) {
          final rawQuestions = rawDiscoverMore[postIndex] as List<dynamic>? ?? [];
          discoverQuestions.addAll(
            rawQuestions
                .map((q) => q.toString().trim())
                .where((q) => q.isNotEmpty)
                .take(5),
          );
        }

        results.add(FeedContentResult(
          contents: contents,
          score: score,
          discoverMoreQuestions: discoverQuestions,
        ));
      }
    }

    return results;
  }
}
```

---

## Phase 5: Update Feed Generation Service

### 5.1 Pass discoverMoreQuestions when creating PostModel

**File**: `lib/shared/services/feed_generation_service.dart`

```dart
// When creating PostModel from FeedContentResult, add:
discoverMoreQuestions: result.discoverMoreQuestions,
```

---

## Phase 6: Update System Prompt

### 6.1 Update feed_content_system.txt

**File**: `assets/prompts/feed_content_system.txt`

Add at the end:
```
For each post, also generate 0-5 "Discover More" questions:
- Short curiosity-sparking questions (under 50 chars each)
- Related to the post content
- Examples: "Why do startups fail?", "How does compound interest work?"
- Think "what would make someone want to learn more?"
```

---

## Phase 7: Update Thread Screen

### 7.1 Update _buildDiscoverMoreSection

**File**: `lib/features/home/screens/thread_screen.dart`

Replace hardcoded section with dynamic content from post:

```dart
Widget _buildDiscoverMoreSection() {
  // Hide if no questions
  if (widget.post.discoverMoreQuestions.isEmpty) {
    return const SizedBox.shrink();
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Discover More',
              style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
            ),
            Icon(Icons.add_circle_outline, color: AppColors.text, size: 20),
          ],
        ),
      ),
      const Divider(height: 1, color: AppColors.lightGrey2),
      ...widget.post.discoverMoreQuestions.map((question) => Column(
        children: [
          _DiscoverItem(title: question),
          const Divider(height: 1, color: AppColors.lightGrey2),
        ],
      )),
    ],
  );
}
```

### 7.2 Create _DiscoverItem widget

```dart
class _DiscoverItem extends StatelessWidget {
  final String title;

  const _DiscoverItem({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppFonts.bodySmall(color: AppColors.text01),
            ),
          ),
          Icon(Icons.chevron_right, color: AppColors.text02, size: 18),
        ],
      ),
    );
  }
}
```

---

## File Summary

### Files to Modify:
1. `lib/shared/domain/models/post_model.dart` - Add `discoverMoreQuestions` field
2. `lib/shared/domain/entities/local/post_local_entity.dart` - Add HiveField for storage
3. `lib/shared/ai/functions/generate_feed_content_function.dart` - Add `discoverMore` schema
4. `lib/shared/ai/models/feed_content_result.dart` - Parse `discoverMore` from AI
5. `lib/shared/services/feed_generation_service.dart` - Pass questions to PostModel
6. `assets/prompts/feed_content_system.txt` - Add discover more instructions
7. `lib/features/home/screens/thread_screen.dart` - Display questions from post

### Build Step:
```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Testing Checklist

- [ ] New posts generate with 0-5 discover more questions
- [ ] Questions are stored in Hive and persist across app restarts
- [ ] Thread screen displays questions from post (no loading)
- [ ] Empty questions list hides the section
- [ ] Questions are short and relevant to post content
- [ ] Old posts without questions still work (backward compatible)

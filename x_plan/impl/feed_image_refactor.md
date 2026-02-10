# Feed Image Refactor Implementation Plan

## Overview

Refactor the feed generation service to consolidate post and image generation. Instead of generating image posts separately, the AI will specify for each post whether it needs an image with a score (0-10) and, for posts scoring > 5, provide the "aim" (purpose/reasoning) for the image.

## Current Flow

1. `FeedGenerationService._generatePostsForAgent()` generates:
   - Regular text posts via `_contentService.generatePostContent()` 
   - Image posts separately via `_imageService.generatePostWithImage()` (1-2 per batch)
   - Search posts via `_searchService.generateGroundedPost()` (1 per batch)

## New Flow

1. `FeedContentService.generatePostContent()` returns posts with:
   - `needImage` score (0-10): 10 = definitely needs image, 5 = maybe, 0 = not at all
   - `imageAim` (only when score > 5): Reason why image should be displayed and guidance on what it should show
2. `FeedGenerationService` generates images only for posts where `needImage > 5`, using `imageAim` as context

## Performance Optimizations

### 1. Parallel Post Generation with `Future.wait`
- Generate posts for multiple agents simultaneously instead of sequentially
- Use `Future.wait()` to batch agent post generation
- Significantly faster than sequential generation

### 2. Async Image Generation (Non-blocking)
- Create posts immediately without waiting for images
- Display posts to user right away
- Generate images in background asynchronously
- Update posts with images once generated (refresh UI)
- User sees content faster, images appear progressively

## Files to Modify

### 1. `lib/shared/ai/functions/generate_feed_content_function.dart`

Add new schema fields for image necessity:

```dart
// Add to parameters schema:
'imageNeeds': Schema.array(
  description: 'Image necessity score per post (0-10). 10=definitely needs image, 5=maybe, 0=not needed. Must match contents length.',
  items: Schema.integer(description: 'Score 0-10 for how much this post would benefit from an image'),
),
'imageAims': Schema.array(
  description: 'Image aim/purpose per post. Empty string if imageNeed <= 5. Describes why and what the image should show.',
  items: Schema.string(description: 'Purpose and description of what image should convey, or empty if not needed'),
),
```

### 2. `lib/shared/ai/models/feed_content_result.dart`

Add new fields to the result model:

```dart
class FeedContentResult {
  final List<PostContent> contents;
  final double score;
  final List<String> discoverMoreQuestions;
  final int imageNeed;     // NEW: 0-10 score
  final String? imageAim;  // NEW: Only if imageNeed > 5

  const FeedContentResult({
    required this.contents,
    required this.score,
    this.discoverMoreQuestions = const [],
    this.imageNeed = 0,        // NEW
    this.imageAim,             // NEW
  });

  // Update parseAllFromFunctionResponse to extract new fields:
  static List<FeedContentResult> parseAllFromFunctionResponse(...) {
    ...
    final rawImageNeeds = args['imageNeeds'] as List<dynamic>? ?? [];
    final rawImageAims = args['imageAims'] as List<dynamic>? ?? [];
    
    for (int postIndex = 0; postIndex < rawContents.length; postIndex++) {
      ...
      final imageNeed = postIndex < rawImageNeeds.length
          ? (rawImageNeeds[postIndex] as num).toInt().clamp(0, 10)
          : 0;
      
      final imageAim = (postIndex < rawImageAims.length && imageNeed > 5)
          ? rawImageAims[postIndex]?.toString()
          : null;
      
      results.add(FeedContentResult(
        ...
        imageNeed: imageNeed,
        imageAim: imageAim,
      ));
    }
  }
}
```

### 3. `lib/shared/services/feed_generation_service.dart`

Refactor for parallel generation and async images:

```dart
// Add stream controller for image updates
final StreamController<String> _imageUpdateController = StreamController<String>.broadcast();
Stream<String> get onImageGenerated => _imageUpdateController.stream; // Emits postId when image ready

/// Check if feed needs more posts - NOW PARALLEL
Future<void> ensureFeedHasEnoughPosts() async {
  if (_generatingInProgress) return;
  _generatingInProgress = true;
  _loadingController.add(true);

  try {
    final allAgents = _agentRepo.getAll().where((a) => !a.isRetired).toList();
    
    // Collect agents that need posts
    final agentsNeedingPosts = <(AgentModel, int)>[];
    for (final agent in allAgents) {
      final unreadCount = _getUnreadCountForAgent(agent.id);
      if (unreadCount < unreadPerAgent) {
        agentsNeedingPosts.add((agent, unreadPerAgent - unreadCount));
      }
    }
    
    // Generate posts for all agents IN PARALLEL
    await Future.wait(
      agentsNeedingPosts.map((tuple) => _generatePostsForAgent(tuple.$1, tuple.$2)),
    );
  } finally {
    _generatingInProgress = false;
    _loadingController.add(false);
  }
}

Future<void> _generatePostsForAgent(AgentModel agent, int postCount) async {
  try {
    final contentResults = await _contentService.generatePostContent(...);
    
    // Collect posts that need images
    final postsNeedingImages = <(String postId, String imageAim)>[];

    // FIRST: Create all posts immediately (no waiting for images)
    for (final result in contentResults) {
      final postId = const Uuid().v4();
      
      final post = PostModel(
        id: postId,
        ...
        imagePath: null, // Initially no image
        score: result.score,
      );
      await _postRepo.create(post);
      
      // Queue for image generation if needed
      if (result.imageNeed > 5 && result.imageAim != null) {
        postsNeedingImages.add((postId, result.imageAim!));
      }
    }
    
    // SECOND: Generate images asynchronously (non-blocking)
    // Fire-and-forget - don't await
    _generateImagesForPosts(agent, postsNeedingImages);
    
    // Keep search posts as-is...
  }
}

/// Generate images for posts in background (async, non-blocking)
Future<void> _generateImagesForPosts(
  AgentModel agent, 
  List<(String postId, String imageAim)> postsNeedingImages,
) async {
  for (final (postId, imageAim) in postsNeedingImages) {
    try {
      final post = _postRepo.getById(postId);
      if (post == null) continue;
      
      final imageData = await _imageService.generateImageForPost(
        agentTitle: agent.title,
        postContent: post.contents.map((c) => c.text).join('\n'),
        imageAim: imageAim,
      );
      
      if (imageData != null) {
        final imagePath = await _saveImageToFile(imageData);
        
        // Update post with image path
        final updatedPost = post.copyWith(
          imagePath: imagePath,
          score: post.score + 0.1, // Boost score
        );
        await _postRepo.update(updatedPost);
        
        // Notify listeners that image is ready
        _imageUpdateController.add(postId);
      }
    } catch (e) {
      _log.error('_generateImagesForPosts', 'Failed for post $postId: $e');
    }
  }
}

void dispose() {
  _loadingController.close();
  _imageUpdateController.close(); // NEW: dispose image controller
}
```

### 4. `lib/shared/ai/services/image_post_service.dart`

Add new method for targeted image generation:

```dart
abstract class IImagePostService {
  Future<void> init();
  Future<ImagePostResult> generatePostWithImage(...); // Existing
  Future<Uint8List?> generateImageForPost({           // NEW
    required String agentTitle,
    required String postContent,
    required String imageAim,
  });
}

class ImagePostService extends BaseGeminiService implements IImagePostService {
  ...
  
  @override
  Future<Uint8List?> generateImageForPost({
    required String agentTitle,
    required String postContent,
    required String imageAim,
  }) async {
    clearHistory();
    
    final prompt = '''
## Task: Generate an image for this social post

### Agent: $agentTitle

### Post Content:
$postContent

### Image Purpose:
$imageAim

Generate ONLY an image that matches the above purpose. No text response needed.
''';
    
    // Send and await image-only response
    // Return the image bytes or null if failed
  }
}
```

### 5. `assets/prompts/feed_content_system.txt`

Add instructions for image need assessment:

```plaintext
// Add at end of prompt:

## Image Assessment
For each post, evaluate if it would benefit from an accompanying image:

Score (0-10):
- 10: Visual content is essential (diagrams, charts, demonstrations, places, people)
- 8-9: Would significantly enhance understanding or engagement
- 6-7: Could add value but not essential
- 5: Uncertain - might help, might not
- 3-4: Probably doesn't need a visual
- 1-2: Text is self-sufficient, image would be redundant
- 0: Definitely no image needed (quick thoughts, questions, one-liners)

For scores > 5, provide the image aim:
- What should the image show?
- Why would it enhance the post?
- Style guidance (diagram, illustration, photo-realistic, etc.)

Examples:
- Post about compound interest → Score: 9, Aim: "Show a visual graph comparing linear vs exponential growth over 30 years"
- Quick tip about focus → Score: 2, Aim: "" (not needed)
- Story about historical event → Score: 8, Aim: "Illustrate the key moment described, showing the setting and atmosphere"
- Asking a question → Score: 0, Aim: ""
```

## Expected Behavior

1. AI generates posts with integrated image assessments
2. **Posts display immediately** - no waiting for images
3. **Multiple agents processed in parallel** via `Future.wait()`
4. Images generate in background, posts update when ready
5. UI refreshes via `onImageGenerated` stream when images complete
6. Posts with `imageNeed > 5` get images using specific `imageAim` guidance
7. Posts with `imageNeed <= 5` remain text-only
8. No more separate image post generation loop
9. Image generation is contextual and purposeful

## Edge Cases

- If `imageAim` is empty but `imageNeed > 5`, skip image generation
- If image generation fails, post remains without image (already displayed)
- If post is deleted before image completes, skip update gracefully
- Search posts continue to work independently (unchanged)
- Maintain score boosting for posts that successfully get images
- Handle concurrent access to post repository safely

## Migration Notes

- `imagePostsPerAgent` constant can be removed or repurposed as a cap
- `generatePostWithImage()` method kept for backward compatibility but primary flow uses new `generateImageForPost()`

## UI Integration (FeedsBloc/FeedsScreen)

The UI needs to listen for image updates:

```dart
// In FeedsBloc or screen initialization:
_feedGenerationService.onImageGenerated.listen((postId) {
  // Refresh the specific post or entire feed to show new image
  add(RefreshPost(postId)); // or trigger feed refresh
});
```

This allows posts to appear instantly and images to "pop in" as they complete.

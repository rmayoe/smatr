# AI Image Generation Feature

## Overview
Add AI-generated images to posts by creating a new service that generates both post content and related images. This feature uses Gemini's image generation capabilities (`gemini-2.5-flash-image` model) to create contextually relevant images alongside text content.

## Key Requirements
- Create a new service for generating posts WITH images (separate from `FeedContentService`)
- Each agent should generate a post together with a relevant image
- Images should be contextually related to the post (e.g., historical figures, educational diagrams)
- Update `BaseGeminiService` to support image output modality
- Update `PostModel` and persistence layer to store image bytes
- Update `FeedGenerationService` to use `ImagePostService` for image posts
- Update UI (`PostCard`, `ThreadScreen`) to display images when present
- Keep existing `FeedContentService` unchanged (for text-only posts)

## Gemini Image Generation Notes
- Model: `gemini-2.5-flash-image` (supports image output)
- **CRITICAL**: Must include `responseModalities: [ResponseModality.text, ResponseModality.image]` in GenerationConfig
- Images are returned as `InlineDataPart` in the response
- Model always returns BOTH text and images (cannot return only images)
- Generated images are PNG format, max 1024px for flash model

---

## Files to Create/Modify

### 1. Update `lib/shared/ai/base/base_gemini_service.dart`
Add support for image output modality in initialization.

```dart
// Add to initialize() method parameters:
Future<void> initialize({
  String? systemPromptFile,
  String? systemPromptText,
  bool onlyFunctionCalls = false,
  String modelName = 'models/gemini-2.5-flash',
  bool enableImageOutput = false,  // NEW PARAMETER
}) async {
  ...
  
  _model = ai.generativeModel(
    model: modelName,
    tools: ...,
    systemInstruction: ...,
    generationConfig: GenerationConfig(
      temperature: 0.55,
      // Add response modalities for image output
      responseModalities: enableImageOutput
          ? [ResponseModality.text, ResponseModality.image]
          : null,
    ),
    toolConfig: ...,
  );
  ...
}
```

### 2. Update `lib/shared/ai/models/ai_response.dart`
Add `parts` field to `GeminiResponse` to access raw content parts (text + images).

```dart
// Add to GeminiResponse class:
class GeminiResponse {
  final String? text;
  final List<FunctionCall> functionCalls;
  final List<Part> parts;  // NEW: Raw content parts

  GeminiResponse({
    this.text,
    this.functionCalls = const [],
    this.parts = const [],  // NEW
  });

  factory GeminiResponse.fromGenerate(GenerateContentResponse response) {
    return GeminiResponse(
      text: response.text,
      functionCalls: response.functionCalls.toList(),
      parts: response.candidates?.firstOrNull?.content.parts ?? [],  // NEW
    );
  }
}
```

### 3. Create `lib/shared/ai/models/image_post_result.dart`
Model for post content with image data.

```dart
import 'dart:math';
import 'dart:typed_data';
import 'package:practae/shared/domain/models/post_content.dart';

/// Result model for AI-generated post with image
class ImagePostResult {
  final List<PostContent> contents;
  final Uint8List? imageData;  // PNG image bytes from Gemini
  final String? imageMimeType; // e.g., 'image/png'
  final double score;

  const ImagePostResult({
    required this.contents,
    this.imageData,
    this.imageMimeType,
    required this.score,
  });

  bool get hasImage => imageData != null && imageData!.isNotEmpty;
  bool get isThread => contents.length > 1;
  
  /// Generate a random score (consistent with FeedContentResult behavior)
  static double generateScore() => Random().nextDouble();
}
```

### 4. Create `lib/shared/ai/services/image_post_service.dart`
New service specifically for generating posts with images.

```dart
import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/ai/models/image_post_result.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/domain/models/post_content.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('ImagePostService');

/// Interface for ImagePostService
abstract class IImagePostService {
  Future<void> init();
  Future<ImagePostResult> generatePostWithImage({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  });
}

/// AI service for generating posts with contextual images
class ImagePostService extends BaseGeminiService implements IImagePostService {
  @override
  List<BaseFunctionCall> get functionDeclarations => []; // No function calls needed

  @override
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString(
      'assets/prompts/image_post_system.txt',
    );
    
    await initialize(
      systemPromptText: systemPrompt,
      modelName: 'gemini-2.5-flash-image',
      enableImageOutput: true,
    );
  }

  @override
  Future<ImagePostResult> generatePostWithImage({...}) async {
    clearHistory();
    final prompt = _buildPrompt(...);
    
    final completer = Completer<ImagePostResult>();
    late StreamSubscription<GeminiResponse> subscription;
    
    subscription = responseStream.listen(
      (response) {
        final textParts = <String>[];
        Uint8List? imageData;
        String? imageMimeType;
        
        for (final part in response.parts) {
          if (part is TextPart) {
            textParts.add(part.text);
          } else if (part is InlineDataPart) {
            imageData = part.bytes;
            imageMimeType = part.mimeType;
          }
        }
        
        final contents = textParts.indexed
            .map((e) => PostContent(text: e.$2, index: e.$1))
            .toList();
        
        if (!completer.isCompleted) {
          completer.complete(ImagePostResult(
            contents: contents,
            imageData: imageData,
            imageMimeType: imageMimeType,
            score: ImagePostResult.generateScore(),  // Random score like FeedContentResult
          ));
        }
        subscription.cancel();
      },
      onError: (error) { ... },
    );

    await sendMessage(prompt);
    return completer.future.timeout(const Duration(seconds: 90), ...);
  }

  String _buildPrompt({...}) { ... }
}
```

### 5. Update `lib/shared/domain/models/post_model.dart`
Add optional image path field to PostModel. Store path instead of bytes for efficiency.

```dart
import 'dart:io';

class PostModel with EquatableMixin {
  // ... existing fields ...
  
  // NEW: Image file path (stored in app documents directory)
  final String? imagePath;

  const PostModel({
    // ... existing params ...
    this.imagePath,
  });

  /// Returns true if post has an attached image
  bool get hasImage => imagePath != null && imagePath!.isNotEmpty;
  
  /// Get image file (check exists before using)
  File? get imageFile => imagePath != null ? File(imagePath!) : null;

  PostModel copyWith({
    // ... existing params ...
    String? imagePath,
  }) {
    return PostModel(
      // ... existing ...
      imagePath: imagePath ?? this.imagePath,
    );
  }

  @override
  List<Object?> get props => [
    // ... existing ...
    imagePath,
  ];
}
```

### 6. Update `lib/shared/domain/entities/local/post_local_entity.dart`
Add Hive field for image path. Store file path instead of raw bytes for efficiency.

> **⚠️ BACKWARD COMPATIBILITY**: New Hive fields MUST be nullable to ensure existing stored records (without these fields) can still be loaded.

```dart
class PostLocalEntity {
  // ... existing fields ...
  
  // NEW: Store image file path (not bytes) for efficiency
  @HiveField(10)
  final String? imagePath;

  PostLocalEntity({
    // ... existing ...
    this.imagePath,
  });

  factory PostLocalEntity.fromModel(PostModel model) {
    return PostLocalEntity(
      // ... existing ...
      imagePath: model.imagePath,
    );
  }

  PostModel toModel() {
    return PostModel(
      // ... existing ...
      imagePath: imagePath,
    );
  }
}
```

### 7. Update `lib/shared/services/feed_generation_service.dart`
Add image post service and generate image posts alongside regular posts.

```dart
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:practae/shared/ai/services/image_post_service.dart';
// ... existing imports ...

class FeedGenerationService {
  final PostRepository _postRepo;
  final IAgentRepository _agentRepo;
  final IFeedContentService _contentService;
  final IImagePostService _imageService;  // NEW
  
  // ... existing constants ...
  static const int imagePostsPerAgent = 2;  // NEW: Generate 2 image posts per batch

  FeedGenerationService(
    this._postRepo, 
    this._agentRepo, 
    this._contentService,
    this._imageService,  // NEW
  );

  Future<void> _generatePostsForAgent(AgentModel agent, int postCount) async {
    try {
      // Generate regular text posts
      final contentResults = await _contentService.generatePostContent(...);
      for (final result in contentResults) {
        final post = PostModel(
          // ... existing fields ...
          imagePath: null,
        );
        await _postRepo.create(post);
      }

      // NEW: Generate image posts (1-2 per batch)
      final imagePostCount = min(imagePostsPerAgent, postCount);
      for (int i = 0; i < imagePostCount; i++) {
        try {
          final imageResult = await _imageService.generatePostWithImage(
            agentTitle: agent.title,
            agentSummary: agent.summary.summary,
            preferredContent: agent.preferredContent,
            personalization: agent.personalization,
          );
          
          // Save image to file if present
          String? imagePath;
          if (imageResult.hasImage) {
            imagePath = await _saveImageToFile(imageResult.imageData!);
          }
          
          final post = PostModel(
            id: const Uuid().v4(),
            title: agent.title,
            contents: imageResult.contents,
            date: _randomTimeToday(),
            agentId: agent.id,
            agentTitle: agent.title,
            agentName: agent.agentName,
            viewed: false,
            impressions: 0,
            score: imageResult.score + 0.1,  // Boost image posts
            imagePath: imagePath,
          );
          await _postRepo.create(post);
        } catch (e) {
          _log.error('_generatePostsForAgent', 'Failed to generate image post: $e');
          // Continue with text posts if image fails
        }
      }
    } catch (e) {
      _log.error('_generatePostsForAgent', 'Failed: $e');
    }
  }
  
  /// Save image bytes to app documents directory
  Future<String> _saveImageToFile(Uint8List imageData) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'post_${const Uuid().v4()}.png';
    final file = File('${directory.path}/images/$fileName');
    
    // Create images directory if it doesn't exist
    await file.parent.create(recursive: true);
    
    // Write image data to file
    await file.writeAsBytes(imageData);
    
    return file.path;
  }
}
```

### 8. Update `lib/features/home/widgets/post_card.dart`
Display image when post contains one.

```dart
import 'dart:io';
// ... existing imports ...

class PostCard extends StatelessWidget {
  final PostModel post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AgentAvatar(agentName: post.agentName),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PostHeader(agentName: post.agentName, date: post.date),
                      const SizedBox(height: 3),
                      _PostContent(...),
                      
                      // NEW: Show image if present
                      if (post.hasImage) ...[
                        const SizedBox(height: 12),
                        _PostImage(imagePath: post.imagePath!),
                      ],
                      
                      const SizedBox(height: 16),
                      const _ActionButtons(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(...),
        ],
      ),
    );
  }
}

/// NEW: Widget to display post image from file
class _PostImage extends StatelessWidget {
  final String imagePath;

  const _PostImage({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(
        File(imagePath),
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}
```

### 9. Update `lib/features/home/screens/thread_screen.dart`
Show image in thread view when present.

```dart
import 'dart:io';

// In _FirstPost widget, after the text content:
class _FirstPost extends StatelessWidget {
  final PostModel post;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ... existing header and text ...
          
          // NEW: Show image if present
          if (post.hasImage) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(post.imagePath!),
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
```

### 10. Create `assets/prompts/image_post_system.txt`
System prompt for image post generation.

```text
You are an AI content creator that generates engaging social media posts WITH relevant images.

GUIDELINES:
- Generate concise, engaging post text (1-4 sentences)
- Always generate a contextually relevant image
- For historical figures: show accurate representations
- For educational content: create diagrams, charts, or visualizations
- For science topics: show experiments, molecules, or phenomena
- For math: show equations, graphs, or geometric illustrations
- Keep images appropriate and informative

OUTPUT:
- First write the post text
- Then generate a related image that enhances understanding
```

### 11. Update `lib/di.dart`
Register the new service and update FeedGenerationService constructor.

```dart
// Add import
import 'package:practae/shared/ai/services/image_post_service.dart';

// Register ImagePostService (after FeedContentService registration)
gi.registerSingletonAsync<IImagePostService>(() async {
  final service = ImagePostService();
  await service.init();
  return service;
});

// Wait for both services
await gi.allReady();

// Update FeedGenerationService to include image service
gi.registerLazySingleton<FeedGenerationService>(
  () => FeedGenerationService(
    gi<PostRepository>(),
    gi<AgentRepository>(),
    gi<IFeedContentService>(),
    gi<IImagePostService>(),  // NEW
  ),
);
```

---

## Post-Implementation: Run Hive Generator
After modifying `PostLocalEntity`, regenerate Hive adapters:

```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

---

## Expected Behavior
1. `FeedGenerationService` generates text posts via `FeedContentService` (existing)
2. Additionally generates 1-2 image posts via `ImagePostService` per agent batch
3. Image posts stored in Hive with `imageData` (Uint8List) and `imageMimeType`
4. UI shows image below post text when `post.hasImage` is true
5. Image posts get slight score boost for feed priority

## Edge Cases
- **No image returned**: Post created without image (text-only fallback)
- **Image generation fails**: Log error, continue with text posts
- **Timeout**: 90 second timeout for image posts
- **Large images**: Images are max 1024px from flash model
- **Content filtering**: Model may refuse certain images

## Testing
- Unit test `ImagePostResult` parsing
- Unit test `PostModel` with image data
- Integration test FeedGenerationService creates both post types
- UI test that `_PostImage` renders correctly

# Search Result Post Service Implementation Plan

## Overview
Create a new AI service that generates posts with relevant Google Search results, similar to `FeedContentService` but enhanced with **grounding** using Google Search. This service will generate posts together with search results and links that are extremely related to the post content.

**Use Cases:**
- Linking specific articles to educational posts
- Showing descriptive images for maths or english explanations
- Providing verified sources for factual content
- Adding credibility with real-world links

> **⚠️ DEPENDENCY**: This plan runs AFTER `ai_image_generation.md` is implemented.
> The image generation plan adds `enableImageOutput` and `parts` to `BaseGeminiService` and `GeminiResponse`.
> This plan builds on those changes by adding `useGoogleSearch` and `groundingMetadata`.

## Key Insights from Firebase AI Logic Documentation

### Grounding with Google Search
- Provides real-time, publicly-available web content
- Increases factual accuracy and reduces hallucinations
- Returns `groundingMetadata` with:
  - `webSearchQueries`: Search queries sent to Google Search
  - `searchEntryPoint`: HTML/CSS for rendering Google Search suggestions (REQUIRED to display)
  - `groundingChunks`: Array of web sources (`uri`, `title`)
  - `groundingSupports`: Links model text segments to sources

### Supported Models for Grounding
- `gemini-3-flash-preview` ✓
- `gemini-3-pro-preview`
- `gemini-2.5-flash`

### Implementation Pattern
```dart
// Enable grounding by adding GoogleSearch as a tool
_model = ai.generativeModel(
  model: modelName,
  tools: [Tool.googleSearch()],
  ...
);
```

---

## Files to Create/Modify

### 1. NEW: `lib/shared/ai/models/search_result.dart`
Model for holding grounding/search result metadata

### 2. NEW: `lib/shared/ai/models/search_post_result.dart`
Result model combining post content with search results

### 3. MODIFY: `lib/shared/ai/base/base_gemini_service.dart`
Add `useGoogleSearch` parameter (builds on image generation changes)

### 4. MODIFY: `lib/shared/ai/models/ai_response.dart`
Add `groundingMetadata` field (builds on image generation changes)

### 5. NEW: `lib/shared/ai/services/search_post_service.dart`
Main service for generating grounded posts (pattern similar to `ImagePostService`)

### 6. NEW: `assets/prompts/search_post_system.txt`
System prompt for search-grounded post generation

### 7. MODIFY: `lib/shared/domain/models/post_model.dart`
Add optional search result fields (builds on image generation changes)

### 8. MODIFY: `lib/shared/domain/entities/local/post_local_entity.dart`
Add Hive fields for search result persistence (nullable for backward compat)

### 9. MODIFY: `lib/features/home/widgets/post_card.dart`
Display search result as a clickable link card (similar to image display)

### 10. MODIFY: `lib/features/home/screens/thread_screen.dart`
Show link card in thread view when present

---

## Pseudo Code

### 1. NEW: `lib/shared/ai/models/search_result.dart`

```dart
/// Model for a single search/grounding result source
class SearchResult {
  final String uri;
  final String title;
  
  const SearchResult({
    required this.uri,
    required this.title,
  });
  
  /// Parse from groundingChunks web object
  factory SearchResult.fromGroundingChunk(dynamic chunk) {
    if (chunk is! Map) return SearchResult(uri: '', title: '');
    final web = chunk['web'] as Map<String, dynamic>?;
    return SearchResult(
      uri: web?['uri']?.toString() ?? '',
      title: web?['title']?.toString() ?? '',
    );
  }
  
  /// Parse list from groundingChunks array
  static List<SearchResult> parseFromChunks(List<dynamic>? chunks) {
    if (chunks == null) return [];
    return chunks
        .map((c) => SearchResult.fromGroundingChunk(c))
        .where((r) => r.uri.isNotEmpty)
        .toList();
  }
}
```

### 2. NEW: `lib/shared/ai/models/search_post_result.dart`

```dart
import 'dart:typed_data';

import 'package:practae/shared/ai/models/search_result.dart';
import 'package:practae/shared/domain/models/post_content.dart';

/// Result model for AI-generated post with search grounding
/// Similar to ImagePostResult but with search results instead of image
class SearchPostResult {
  final List<PostContent> contents;
  final List<SearchResult> searchResults;
  final String? searchSuggestionHtml;
  final List<String> searchQueries;
  final double score;

  const SearchPostResult({
    required this.contents,
    required this.searchResults,
    this.searchSuggestionHtml,
    this.searchQueries = const [],
    required this.score,
  });

  bool get isThread => contents.length > 1;
  bool get hasSearchResults => searchResults.isNotEmpty;
  
  /// Get primary search result (most relevant)
  SearchResult? get primaryResult => 
      searchResults.isNotEmpty ? searchResults.first : null;
}
```

### 3. MODIFY: `lib/shared/ai/base/base_gemini_service.dart`

After image generation adds `enableImageOutput`, add `useGoogleSearch`:

```dart
Future<void> initialize({
  String? systemPromptFile,
  String? systemPromptText,
  bool onlyFunctionCalls = false,
  String modelName = 'models/gemini-2.5-flash',
  bool enableImageOutput = false,  // FROM ai_image_generation.md
  bool useGoogleSearch = false,    // NEW: Enable grounding
}) async {
  // ... existing setup ...

  final ai = FirebaseAI.googleAI();

  // ... prompt loading ...

  // Build tools list
  final List<Tool> tools = [];
  
  // Add function declarations if present
  if (functionDeclarations.isNotEmpty) {
    tools.add(Tool.functionDeclarations(
      functionDeclarations.map((e) => e.toDeclaration()).toList(),
    ));
  }
  
  // NEW: Add Google Search tool for grounding
  if (useGoogleSearch) {
    tools.add(Tool.googleSearch());
  }

  _model = ai.generativeModel(
    model: modelName,
    tools: tools.isEmpty ? null : tools,
    systemInstruction: promptText != null ? Content.text(promptText) : null,
    generationConfig: GenerationConfig(
      temperature: 0.55,
      // FROM ai_image_generation.md
      responseModalities: enableImageOutput
          ? [ResponseModality.text, ResponseModality.image]
          : null,
    ),
    toolConfig: onlyFunctionCalls ? ToolConfig(...) : null,
  );

  _chat = _model.startChat();
}
```

### 4. MODIFY: `lib/shared/ai/models/ai_response.dart`

After image generation adds `parts`, add `groundingMetadata`:

```dart
import 'package:firebase_ai/firebase_ai.dart';

class GeminiResponse {
  final String? text;
  final List<FunctionCall> functionCalls;
  final DateTime timestamp;
  final List<Part> parts;                      // FROM ai_image_generation.md
  final Map<String, dynamic>? groundingMetadata;  // NEW

  GeminiResponse({
    this.text,
    required this.functionCalls,
    required this.timestamp,
    this.parts = const [],              // FROM ai_image_generation.md
    this.groundingMetadata,             // NEW
  });

  factory GeminiResponse.fromGenerate(GenerateContentResponse response) {
    // Extract grounding metadata if present
    Map<String, dynamic>? groundingMetadata;
    final candidates = response.candidates;
    if (candidates != null && candidates.isNotEmpty) {
      final candidate = candidates.first;
      // Check if groundingMetadata exists on candidate
      final gm = candidate.groundingMetadata;
      if (gm != null) {
        groundingMetadata = {
          'webSearchQueries': gm.webSearchQueries,
          'groundingChunks': gm.groundingChunks?.map((c) => {
            'web': {'uri': c.web?.uri, 'title': c.web?.title},
          }).toList(),
          'searchEntryPoint': gm.searchEntryPoint != null
              ? {'renderedContent': gm.searchEntryPoint!.renderedContent}
              : null,
        };
      }
    }
    
    return GeminiResponse(
      text: response.text,
      functionCalls: response.functionCalls.toList(),
      timestamp: DateTime.now(),
      parts: candidates?.firstOrNull?.content.parts ?? [],  // FROM ai_image_generation.md
      groundingMetadata: groundingMetadata,                 // NEW
    );
  }
}

class GeminiError {
  final String message;
  GeminiError(this.message);
}
```

### 5. NEW: `lib/shared/ai/services/search_post_service.dart`

Pattern inspired by `ImagePostService`:

```dart
import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/ai/models/search_post_result.dart';
import 'package:practae/shared/ai/models/search_result.dart';
import 'package:practae/shared/domain/models/post_content.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('SearchPostService');

/// Interface for SearchPostService
abstract class ISearchPostService {
  Future<void> init();
  Future<SearchPostResult> generateGroundedPost({
    required String agentTitle,
    required String agentSummary,
    required String topic,
  });
}

/// AI service for generating posts grounded with Google Search results
/// Similar pattern to ImagePostService but uses grounding instead of image output
class SearchPostService extends BaseGeminiService implements ISearchPostService {
  @override
  List<BaseFunctionCall> get functionDeclarations => []; // No function calls needed

  @override
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString(
      'assets/prompts/search_post_system.txt',
    );
    
    await initialize(
      systemPromptText: systemPrompt,
      modelName: 'gemini-3-flash-preview', // Supports grounding
      useGoogleSearch: true,                // Enable Google Search grounding
    );
  }

  @override
  Future<SearchPostResult> generateGroundedPost({
    required String agentTitle,
    required String agentSummary,
    required String topic,
  }) async {
    clearHistory();

    final prompt = _buildPrompt(
      agentTitle: agentTitle,
      agentSummary: agentSummary,
      topic: topic,
    );

    _log.debug('generateGroundedPost', 'Generating grounded post for: $topic');

    final completer = Completer<SearchPostResult>();

    late StreamSubscription<GeminiResponse> subscription;
    subscription = responseStream.listen(
      (response) {
        _log.debug('generateGroundedPost', 'Received response');
        
        try {
          // Extract text from parts (like ImagePostService does)
          final textParts = <String>[];
          for (final part in response.parts) {
            if (part is TextPart) {
              textParts.add(part.text);
            }
          }
          
          // Build post contents
          final contents = textParts.indexed
              .map((e) => PostContent(text: e.$2, index: e.$1))
              .toList();
          
          // Parse grounding metadata
          final gm = response.groundingMetadata;
          final searchResults = SearchResult.parseFromChunks(
            gm?['groundingChunks'] as List<dynamic>?,
          );
          
          final searchQueries = (gm?['webSearchQueries'] as List<dynamic>?)
              ?.map((q) => q.toString())
              .toList() ?? [];
          
          final searchEntryPoint = gm?['searchEntryPoint'] as Map<String, dynamic>?;
          final searchSuggestionHtml = searchEntryPoint?['renderedContent'] as String?;
          
          final result = SearchPostResult(
            contents: contents,
            searchResults: searchResults,
            searchSuggestionHtml: searchSuggestionHtml,
            searchQueries: searchQueries,
            score: 1.0, // Grounded posts get high score
          );
          
          if (!completer.isCompleted && contents.isNotEmpty) {
            completer.complete(result);
          }
          subscription.cancel();
        } catch (e) {
          _log.error('generateGroundedPost', 'Failed to parse response: $e');
          if (!completer.isCompleted) {
            completer.completeError(e);
          }
          subscription.cancel();
        }
      },
      onError: (error) {
        _log.error('generateGroundedPost', 'Stream error: $error');
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
    );

    try {
      await sendMessage(prompt);
    } catch (e) {
      _log.error('generateGroundedPost', 'Failed to send message: $e');
      subscription.cancel();
      rethrow;
    }

    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {
        subscription.cancel();
        throw TimeoutException('Grounded post generation timed out');
      },
    );
  }

  String _buildPrompt({
    required String agentTitle,
    required String agentSummary,
    required String topic,
  }) {
    return '''
## Agent: $agentTitle

### Summary
$agentSummary

### Topic
$topic

### Task
Generate an educational post about this topic. Use Google Search to find highly relevant, credible sources that support the content.

The search results should be:
- Extremely related to the specific topic
- From authoritative sources (educational sites, research papers, official documentation)
- Helpful for users who want to learn more

For math/science topics: Link to visual explanations, formula references, or step-by-step guides.
For language/literature: Link to examples, analysis, or learning resources.
For general topics: Link to comprehensive articles or trusted encyclopedic sources.

Keep the post concise (1-3 sentences) and engaging.
''';
  }
}
```

### 6. NEW: `assets/prompts/search_post_system.txt`

```
You are an educational content creator that generates social media posts grounded with relevant search results.

Your role is to:
1. Create engaging, educational posts about given topics
2. Use Google Search to find highly relevant, authoritative sources
3. Ensure search results directly support and enhance the post content

Guidelines:
- Posts should be informative but concise (max 280 characters for single posts)
- Search results must be EXTREMELY relevant to the specific topic
- Prefer educational sources: universities, documentation, research papers, reputable tutorials
- For visual subjects (math, science), find diagrams, visualizations, or step-by-step guides
- For text subjects (language, history), find comprehensive articles or examples
- Always verify the relevance of search results before including them

The Google Search grounding will automatically attach relevant sources to your response.
Focus on creating clear, educational content that the sources can enhance.
```

### 7. MODIFY: `lib/shared/domain/models/post_model.dart`

Add optional search result fields (builds on image generation changes):

```dart
class PostModel with EquatableMixin {
  // ... existing fields ...
  // FROM ai_image_generation.md:
  final Uint8List? imageData;
  final String? imageMimeType;
  
  // NEW: Search result fields
  final String? searchResultUrl;    // Primary source URL
  final String? searchResultTitle;  // Primary source title

  const PostModel({
    // ... existing params ...
    this.imageData,
    this.imageMimeType,
    this.searchResultUrl,      // NEW
    this.searchResultTitle,    // NEW
  });

  /// Returns true if post has a search result link
  bool get hasSearchResult => searchResultUrl != null && searchResultUrl!.isNotEmpty;

  PostModel copyWith({
    // ... existing params ...
    String? searchResultUrl,
    String? searchResultTitle,
  }) {
    return PostModel(
      // ... existing ...
      searchResultUrl: searchResultUrl ?? this.searchResultUrl,
      searchResultTitle: searchResultTitle ?? this.searchResultTitle,
    );
  }

  @override
  List<Object?> get props => [
    // ... existing ...
    searchResultUrl,
    searchResultTitle,
  ];
}
```

### 8. MODIFY: `lib/shared/domain/entities/local/post_local_entity.dart`

Add Hive fields for search result persistence.

> **⚠️ BACKWARD COMPATIBILITY**: New Hive fields MUST be nullable to ensure existing stored records (without these fields) can still be loaded. Non-nullable fields would cause deserialization errors for old data.

```dart
class PostLocalEntity {
  // ... existing fields ...
  
  // FROM ai_image_generation.md (HiveField 10-11):
  @HiveField(10)
  final Uint8List? imageData;
  
  @HiveField(11)
  final String? imageMimeType;
  
  // NEW: Nullable for backward compatibility with existing records
  @HiveField(12)
  final String? searchResultUrl;
  
  @HiveField(13)
  final String? searchResultTitle;

  PostLocalEntity({
    // ... existing ...
    this.imageData,           // FROM ai_image_generation.md
    this.imageMimeType,       // FROM ai_image_generation.md
    this.searchResultUrl,     // Optional - old records won't have this
    this.searchResultTitle,   // Optional - old records won't have this
  });

  factory PostLocalEntity.fromModel(PostModel model) {
    return PostLocalEntity(
      // ... existing ...
      imageData: model.imageData,
      imageMimeType: model.imageMimeType,
      searchResultUrl: model.searchResultUrl,
      searchResultTitle: model.searchResultTitle,
    );
  }

  PostModel toModel() {
    return PostModel(
      // ... existing ...
      imageData: imageData,
      imageMimeType: imageMimeType,
      searchResultUrl: searchResultUrl,
      searchResultTitle: searchResultTitle,
    );
  }
}
```

### 9. MODIFY: `lib/features/home/widgets/post_card.dart`

Display search result as a clickable link card below post content (similar to `_PostImage`):

```dart
import 'package:url_launcher/url_launcher.dart';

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
                      
                      // FROM ai_image_generation.md: Show image if present
                      if (post.hasImage) ...[
                        const SizedBox(height: 12),
                        _PostImage(imageData: post.imageData!),
                      ],
                      
                      // NEW: Show search result link card if present
                      if (post.hasSearchResult) ...[
                        const SizedBox(height: 12),
                        _SearchResultCard(
                          url: post.searchResultUrl!,
                          title: post.searchResultTitle,
                        ),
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

/// NEW: Widget to display search result as a clickable link card
class _SearchResultCard extends StatelessWidget {
  final String url;
  final String? title;

  const _SearchResultCard({
    required this.url,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    // Extract domain from URL for display
    final uri = Uri.tryParse(url);
    final domain = uri?.host ?? url;
    
    return GestureDetector(
      onTap: () => _launchUrl(url),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.dark200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.dark300, width: 1),
        ),
        child: Row(
          children: [
            // Link icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.dark300,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.link_rounded,
                color: AppColors.green,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            // Title and domain
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null && title!.isNotEmpty)
                    Text(
                      title!,
                      style: AppFonts.bodySmall(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    domain,
                    style: AppFonts.caption(color: white06),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // External link indicator
            const Icon(
              Icons.open_in_new_rounded,
              color: white06,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
```

### 10. MODIFY: `lib/features/home/screens/thread_screen.dart`

Show link card in thread view when present:

```dart
// In _FirstPost widget, after the text content and image:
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
          
          // FROM ai_image_generation.md: Show image if present
          if (post.hasImage) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                post.imageData!,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ],
          
          // NEW: Show search result link card if present
          if (post.hasSearchResult) ...[
            const SizedBox(height: 12),
            _SearchResultCard(
              url: post.searchResultUrl!,
              title: post.searchResultTitle,
            ),
          ],
        ],
      ),
    );
  }
}

// Reuse the same _SearchResultCard widget from post_card.dart
// Consider extracting to shared widget: lib/widgets/search_result_card.dart
```

---

## Compatibility with ai_image_generation.md

| File | Image Gen Changes | Search Post Changes | Compatible? |
|------|-------------------|---------------------|-------------|
| `BaseGeminiService` | Adds `enableImageOutput` param | Adds `useGoogleSearch` param | ✅ Yes - different params |
| `GeminiResponse` | Adds `parts` field | Adds `groundingMetadata` field | ✅ Yes - different fields |
| `ai_response.dart` | Uses `candidates?.firstOrNull` | Uses same pattern | ✅ Yes - same approach |
| `PostModel` | Adds `imageData`, `imageMimeType` | Adds `searchResultUrl`, `searchResultTitle` | ✅ Yes - different fields |
| `PostLocalEntity` | Adds HiveField 10, 11 | Adds HiveField 12, 13 | ✅ Yes - sequential fields |
| `PostCard` | Adds `_PostImage` widget | Adds `_SearchResultCard` widget | ✅ Yes - different widgets |
| `ThreadScreen` | Shows image in `_FirstPost` | Shows link card in `_FirstPost` | ✅ Yes - additive |
| `SearchPostService` | N/A | New file, pattern from `ImagePostService` | ✅ Yes - inspired by it |

---

## Expected Behavior

1. **Input**: Agent info + topic (e.g., "Pythagorean theorem")
2. **Processing**: 
   - AI generates educational post content
   - Google Search grounding finds relevant sources
   - Response includes both post and grounding metadata
3. **Output**: `SearchPostResult` with:
   - `contents`: The post text (can be thread)
   - `searchResults`: List of relevant sources with URLs and titles
   - `searchSuggestionHtml`: Required HTML for Google Search widget
   - `searchQueries`: What searches were performed

## Edge Cases

- **No grounding results**: Return post without search results (still valid)
- **Network timeout**: 60-second timeout with proper error handling
- **Empty response**: Error if no text parts returned
- **Invalid grounding metadata**: Handle gracefully with empty lists

## Usage Example

```dart
final service = SearchPostService();
await service.init();

final result = await service.generateGroundedPost(
  agentTitle: 'Math Tutor',
  agentSummary: 'Teaching algebra concepts',
  topic: 'Quadratic Formula explanation',
);

// result.contents[0].text -> "The quadratic formula..."
// result.primaryResult?.uri -> "https://khanacademy.org/..."
// result.primaryResult?.title -> "Quadratic Formula | Khan Academy"
// result.hasSearchResults -> true
```

---

## Implementation Order

1. Create `SearchResult` model
2. Create `SearchPostResult` model
3. Modify `BaseGeminiService` to add `useGoogleSearch` (after image gen changes)
4. Modify `GeminiResponse` to add `groundingMetadata` (after image gen changes)
5. Create `search_post_system.txt` prompt
6. Create `SearchPostService`
7. Modify `PostModel` to add search result fields
8. Modify `PostLocalEntity` to add Hive fields (nullable for backward compat)
9. Run `build_runner` to regenerate Hive adapters
10. Update `PostCard` with `_SearchResultCard` widget
11. Update `ThreadScreen` to show link card
12. Add `url_launcher` dependency if not present
13. Test integration

---

## Post-Implementation: Run Hive Generator

After modifying `PostLocalEntity`, regenerate Hive adapters:

```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

---

*Plan created: 2026-02-06*
*Dependency: ai_image_generation.md must be implemented first*

# Implementation Plan: Feed Content & Generation Services

## Overview
Create the AI content service and generation service for the social feed, mirroring the existing `PractaeContentService` and `PractaeGenerationService` patterns. The generation service will automatically generate new posts when active posts (posts that should show in feed) drops below 30.

## Key Logic
- **Active Posts**: Posts where `shouldShowInFeed = true` (i.e., `!viewed || impressions < 2`)
- **Generation Trigger**: If active posts count < 30, generate new posts
- **Post Distribution**: 
  - Total max: 70 posts shared amongst all agents
  - Per-agent max: 25 posts
  - Posts per agent = min(25, 70 / agentCount)
- **Parallel Generation**: Use `Future.wait` to generate posts for all agents concurrently

---

## Phase 1: Feed Content Function

### 1.1 Create GenerateFeedContentFunction

**File**: `lib/shared/ai/functions/generate_feed_content_function.dart`

```dart
/// Generates social feed content (like Twitter/Threads posts)
/// DATA function - returns generated content to AI service
class GenerateFeedContentFunction extends BaseFunctionCall {
  GenerateFeedContentFunction() : super('generate_feed_content', isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Generate social feed content for an agent - can be single post or thread',
      parameters: {
        'contents': Schema.array(
          description: 'Thread content as List<List<String>>. Outer list = thread items ordered by position (0, 1, 2...). Inner list = text content for that position. Single post = [[\"text\"]], Thread = [[\"first\"], [\"second\"], [\"third\"]]',
          items: Schema.array(
            description: 'Text content for this thread position',
            items: Schema.string(
              description: 'The post content text (max 280 chars for single, 500 for thread items)',
            ),
          ),
        ),
      },
    );
  }

  @override
  Future<String> execute(Map<String, Object?> args) async {
    // Data function - handled by service
    return 'Content generated';
  }
}
```

---

## Phase 2: Feed Content Result Model

### 2.1 Create FeedContentResult

**File**: `lib/shared/ai/models/feed_content_result.dart`

```dart
import 'package:practae/shared/domain/models/post_content.dart';

/// Result model for AI-generated feed content
class FeedContentResult {
  final String title;
  final List<PostContent> contents;

  const FeedContentResult({
    required this.title,
    required this.contents,
  });

  /// Whether this is a thread (multiple content pieces)
  bool get isThread => contents.length > 1;

  /// Parse from Gemini function call response
  /// Contents format: List<List<String>> where outer list = position, inner list = text
  factory FeedContentResult.fromFunctionResponse(Map<String, Object?> args) {
    final rawContents = args['contents'] as List<dynamic>? ?? [];
    
    final contents = <PostContent>[];
    for (int i = 0; i < rawContents.length; i++) {
      final innerList = rawContents[i] as List<dynamic>? ?? [];
      // Join inner list texts (typically just one item)
      final text = innerList.map((e) => e.toString()).join(' ');
      if (text.isNotEmpty) {
        contents.add(PostContent(text: text, index: i));
      }
    }
    
    // Ensure at least one content item
    if (contents.isEmpty) {
      contents.add(const PostContent(text: 'Content unavailable', index: 0));
    }

    return FeedContentResult(
      title: args['title'] as String? ?? 'Untitled',
      contents: contents,
    );
  }
}
```

---

## Phase 3: Feed Content Service

### 3.1 Create FeedContentService

**File**: `lib/shared/ai/services/feed_content_service.dart`

```dart
/// Similar to PractaeContentService but for social feed posts
abstract class IFeedContentService {
  Future<void> init();
  Future<FeedContentResult> generatePostContent({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    required int postCount,  // How many posts to generate for this agent
    List<PersonalizeDataModel>? personalization,
  });
}

class FeedContentService extends BaseGeminiService implements IFeedContentService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [GenerateFeedContentFunction()];

  @override
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/feed_content_system.txt');
    await initialize(systemPromptText: systemPrompt);
  }

  @override
  Future<FeedContentResult> generatePostContent({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    required int postCount,
    List<PersonalizeDataModel>? personalization,
  }) async {
    clearHistory();

    final prompt = _buildPrompt(
      agentTitle: agentTitle,
      agentSummary: agentSummary,
      preferredContent: preferredContent,
      postCount: postCount,
      personalization: personalization,
    );

    final completer = Completer<FeedContentResult>();
    late StreamSubscription<GeminiResponse> subscription;
    
    subscription = responseStream.listen(
      (response) {
        if (response.functionCalls.isNotEmpty) {
          final functionCall = response.functionCalls.first;
          if (functionCall.name == 'generate_feed_content') {
            try {
              final result = FeedContentResult.fromFunctionResponse(functionCall.args);
              if (!completer.isCompleted) {
                completer.complete(result);
              }
              subscription.cancel();
            } catch (e) {
              if (!completer.isCompleted) {
                completer.completeError(e);
              }
              subscription.cancel();
            }
          }
        }
      },
      onError: (error) {
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
    );

    await sendMessage(prompt);

    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {
        subscription.cancel();
        throw TimeoutException('Content generation timed out');
      },
    );
  }

  String _buildPrompt({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    required int postCount,
    List<PersonalizeDataModel>? personalization,
  }) {
    final buffer = StringBuffer();
    
    buffer.writeln('## Agent: $agentTitle');
    buffer.writeln();
    buffer.writeln('### Summary');
    buffer.writeln(agentSummary);
    buffer.writeln();
    buffer.writeln('### Preferred Content Format');
    buffer.writeln(preferredContent.join(', '));
    buffer.writeln();
    
    if (personalization != null && personalization.isNotEmpty) {
      buffer.writeln('### User Preferences');
      for (final pref in personalization) {
        buffer.writeln('- ${pref.question}: ${pref.selectedAnswers.join(", ")}');
      }
      buffer.writeln();
    }
    
    buffer.writeln('### Task');
    buffer.writeln('Generate $postCount engaging social posts about $agentTitle.');
    buffer.writeln('Mix single posts and threads (2-5 part threads).');
    buffer.writeln('Make content educational, bite-sized, and engaging like Twitter/Threads.');

    return buffer.toString();
  }
}
```

---

## Phase 4: System Prompt

### 4.1 Create Feed Content System Prompt

**File**: `assets/prompts/feed_content_system.txt`

```text
You are a social content generator for Practae, creating engaging micro-learning posts like Twitter/Threads.

Your job is to generate bite-sized educational content based on an agent's configuration.

## Content Types

1. **Single Post**: One focused insight (max 280 characters)
   - Quick tip, fact, or thought
   - Complete in itself
   
2. **Thread**: 2-5 connected posts (max 500 chars each)
   - Progressive learning story
   - Each post builds on previous
   - First post hooks, last post concludes

## Guidelines

- **Engaging**: Hook readers in first line
- **Concise**: Twitter-style brevity
- **Educational**: Always teach something valuable
- **Conversational**: Friendly, not academic
- **Actionable**: Give readers something to try/think about

## User Preferences
Adjust based on:
- Skill level (Beginner/Intermediate/Advanced)
- Learning style (Examples, Analogies, Step-by-step, etc.)
- Tone preferences

## Output
Use the generate_feed_content function to return:
- title: Engaging topic description
- isThread: true for multi-post, false for single
- contents: Array of {text, index} objects
```

---

## Phase 5: Feed Generation Service

### 5.1 Create FeedGenerationService

**File**: `lib/shared/services/feed_generation_service.dart`

```dart
const _log = AppLog('FeedGenerationService');

/// Service responsible for generating social feed posts
/// Maintains minimum 30 active posts across all agents
/// Max 70 total posts shared, max 25 per agent
class FeedGenerationService {
  final PostRepository _postRepo;
  final IAgentRepository _agentRepo;
  final IFeedContentService _contentService;
  bool _generatingInProgress = false;

  static const int minActivePosts = 30;
  static const int maxTotalPosts = 70;
  static const int maxPerAgent = 25;

  FeedGenerationService(this._postRepo, this._agentRepo, this._contentService);

  /// Check if feed needs more posts and generate if needed
  Future<void> ensureFeedHasEnoughPosts() async {
    if (_generatingInProgress) return;
    _generatingInProgress = true;

    try {
      final activePosts = _postRepo.getFeedPosts();
      final activeCount = activePosts.length;

      _log.debug('ensureFeedHasEnoughPosts', 'Active posts: $activeCount / $minActivePosts minimum');

      if (activeCount < minActivePosts) {
        await _generatePostsForAllAgents();
      }
    } finally {
      _generatingInProgress = false;
    }
  }

  /// Generate posts for all non-retired agents in parallel
  Future<void> _generatePostsForAllAgents() async {
    final allAgents = _agentRepo.getAll().where((a) => !a.isRetired).toList();
    if (allAgents.isEmpty) return;

    // Calculate posts per agent: min(25, 70 / agentCount)
    final postsPerAgent = (maxTotalPosts / allAgents.length).floor().clamp(1, maxPerAgent);

    _log.debug('_generatePostsForAllAgents', 
      'Generating $postsPerAgent posts each for ${allAgents.length} agents');

    // Generate for all agents in parallel
    final futures = allAgents.map((agent) => _generatePostsForAgent(agent, postsPerAgent));
    await Future.wait(futures);

    _log.debug('_generatePostsForAllAgents', 'Parallel generation complete');
  }

  /// Generate posts for a single agent using AI
  Future<void> _generatePostsForAgent(AgentModel agent, int postCount) async {
    try {
      _log.debug('_generatePostsForAgent', 'Generating $postCount posts for agent: ${agent.title}');

      final contentResult = await _contentService.generatePostContent(
        agentTitle: agent.title,
        agentSummary: agent.summary.summary,
        preferredContent: agent.preferredContent,
        postCount: postCount,
        personalization: agent.personalization,
      );

      final post = PostModel(
        id: const Uuid().v4(),
        title: contentResult.title,
        contents: contentResult.contents,
        date: DateTime.now(),
        agentId: agent.id,
        agentTitle: agent.title,
        viewed: false,
        impressions: 0,
      );

      await _postRepo.create(post);
      _log.debug('_generatePostsForAgent', 'Created post: ${post.title} (${post.threadLength} items)');
    } catch (e) {
      _log.error('_generatePostsForAgent', 'Failed to generate posts for ${agent.title}: $e');
      // No fallback - just log and continue
    }
  }

  /// Called when an agent is deleted - remove all posts
  Future<void> onAgentDeleted(String agentId) async {
    await _postRepo.deleteAllForAgent(agentId);
  }
}
```

---

## Phase 6: DI Registration & Integration

### 6.1 Update di.dart

**File**: `lib/di.dart`

```dart
// Add imports
import 'package:practae/shared/ai/services/feed_content_service.dart';
import 'package:practae/shared/services/feed_generation_service.dart';

// In setupDI():

// Register FeedContentService
gi.registerSingletonAsync<IFeedContentService>(() async {
  final service = FeedContentService();
  await service.init();
  return service;
});

// Register FeedGenerationService (depends on PostRepository, AgentRepository, FeedContentService)
gi.registerLazySingleton<FeedGenerationService>(
  () => FeedGenerationService(
    gi<PostRepository>(),
    gi<IAgentRepository>(),
    gi<IFeedContentService>(),
  ),
);
```

### 6.2 Update main.dart

**File**: `lib/main.dart`

```dart
// Add import
import 'package:practae/shared/services/feed_generation_service.dart';

// In main() after setupDI and auth check:
final feedGenService = gi<FeedGenerationService>();
await feedGenService.ensureFeedHasEnoughPosts();
```

### 6.3 Update FeedsBloc

**File**: `lib/features/home/blocs/feeds_bloc/feeds_bloc.dart`

```dart
// Add generation service call in loadFeed()
class FeedsBloc extends Cubit<FeedsState> {
  final _postRepo = gi<PostRepository>();
  final _generationService = gi<FeedGenerationService>();

  Future<void> loadFeed() async {
    emit(state.copyWith(status: CubitStatus.loading));
    
    try {
      // Ensure we have enough posts first
      await _generationService.ensureFeedHasEnoughPosts();
      
      final posts = _postRepo.getFeedPosts();
      emit(state.copyWith(
        status: CubitStatus.success,
        posts: posts,
        hasMore: posts.length >= 30,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CubitStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> refreshFeed() async {
    // Check if new posts needed
    await _generationService.ensureFeedHasEnoughPosts();
    
    final posts = _postRepo.getFeedPosts();
    emit(state.copyWith(posts: posts));
  }
}
```

---

## Phase 7: Update create_agent_function

### 7.1 Trigger feed generation on agent creation

**File**: `lib/shared/ai/functions/create_agent_function.dart`

```dart
// After agent is created, also generate feed post:
final feedGenService = gi<FeedGenerationService>();
await feedGenService.ensureFeedHasEnoughPosts();
```

---

## File Summary

### New Files to Create:
1. `lib/shared/ai/functions/generate_feed_content_function.dart`
2. `lib/shared/ai/models/feed_content_result.dart`
3. `lib/shared/ai/services/feed_content_service.dart`
4. `lib/shared/services/feed_generation_service.dart`
5. `assets/prompts/feed_content_system.txt`

### Files to Modify:
1. `lib/di.dart` - Add FeedContentService and FeedGenerationService registrations
2. `lib/main.dart` - Call ensureFeedHasEnoughPosts on startup
3. `lib/features/home/blocs/feeds_bloc/feeds_bloc.dart` - Integrate generation service
4. `lib/shared/ai/functions/create_agent_function.dart` - Trigger feed generation

---

## Testing Checklist
- [ ] App starts with no errors
- [ ] FeedContentService initializes successfully
- [ ] Feed generation triggers when active posts < 30
- [ ] Posts are created for each non-retired agent
- [ ] Fallback posts work when AI fails
- [ ] New agents trigger feed generation
- [ ] Deleted agents have posts removed

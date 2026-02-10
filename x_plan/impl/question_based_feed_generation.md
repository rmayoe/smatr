# Question-Based Feed Generation

## Overview

Refactor the feed generation system to generate posts based on answering questions from suggested topics, rather than generating random content based on topics.

**Key Changes:**
1. Posts are answers to specific questions from `suggestedTopics`
2. Each post stores the `questionId` it answers
3. When a post is viewed, the question is added to `answeredQuestions` in the agent
4. Questions in `answeredQuestions` are never asked again
5. New prompt focuses on answering questions, not creating random posts

---

## Phase 1: Update Domain Models

### 1.1 Update PostModel

**File**: `lib/shared/domain/models/post_model.dart`

Add `questionId` and `question` fields to track which question the post answers:

```dart
class PostModel with EquatableMixin {
  // ... existing fields ...
  
  // Question this post answers (nullable for backward compatibility)
  final String? questionId;
  final String? question;  // The actual question text
  
  const PostModel({
    // ... existing params ...
    this.questionId,
    this.question,
  });
  
  // ... update copyWith ...
  PostModel copyWith({
    // ... existing params ...
    String? questionId,
    String? question,
  }) {
    return PostModel(
      // ... existing ...
      questionId: questionId ?? this.questionId,
      question: question ?? this.question,
    );
  }
  
  // ... update props ...
  @override
  List<Object?> get props => [
    // ... existing ...
    questionId,
    question,
  ];
}
```

### 1.2 Update AgentModel

**File**: `lib/shared/domain/models/agent_model.dart`

Add `answeredQuestions` field to track questions already answered:

```dart
class AgentModel with EquatableMixin {
  // ... existing fields ...
  
  // Questions that have been answered (never ask again)
  final List<String> answeredQuestions;
  
  const AgentModel({
    // ... existing params ...
    this.answeredQuestions = const [],
  });
  
  // ... update copyWith ...
  AgentModel copyWith({
    // ... existing params ...
    List<String>? answeredQuestions,
  }) {
    return AgentModel(
      // ... existing ...
      answeredQuestions: answeredQuestions ?? this.answeredQuestions,
    );
  }
  
  // ... update props ...
  @override
  List<Object?> get props => [
    // ... existing ...
    answeredQuestions,
  ];
}
```

### 1.3 Helper: Get Unanswered Questions

Add helper method to `AgentModel`:

```dart
/// Get all unanswered questions from suggested topics
List<SuggestedQuestionModel> getUnansweredQuestions() {
  if (suggestedTopics == null || suggestedTopics!.isEmpty) return [];
  
  final allQuestions = suggestedTopics!
      .expand((topic) => topic.questions)
      .toList();
  
  return allQuestions
      .where((q) => !answeredQuestions.contains(q.id))
      .toList();
}
```

---

## Phase 2: Update Local Entities

### 2.1 Update PostLocalEntity

**File**: `lib/shared/domain/entities/local/post_local_entity.dart`

Note: `question` already exists at HiveField 18, add `questionId` at 19.

```dart
@HiveType(typeId: 31)
class PostLocalEntity {
  // ... existing fields ...
  
  @HiveField(18)
  final String? question;  // The actual question text (already exists)
  
  @HiveField(19)  // NEW field
  final String? questionId;
  
  PostLocalEntity({
    // ... existing params ...
    this.question,
    this.questionId,
  });
  
  factory PostLocalEntity.fromModel(PostModel model) {
    return PostLocalEntity(
      // ... existing ...
      question: model.question,
      questionId: model.questionId,
    );
  }
  
  PostModel toModel() {
    return PostModel(
      // ... existing ...
      question: question,
      questionId: questionId,
    );
  }
}
```

### 2.2 Update AgentLocalEntity

**File**: `lib/shared/domain/entities/local/agent_local_entity.dart`

```dart
@HiveType(typeId: 21)
class AgentLocalEntity {
  // ... existing fields ...
  
  @HiveField(11)  // Next available field
  final List<String>? answeredQuestions;
  
  AgentLocalEntity({
    // ... existing params ...
    this.answeredQuestions,
  });
  
  factory AgentLocalEntity.fromModel(AgentModel model) {
    return AgentLocalEntity(
      // ... existing ...
      answeredQuestions: model.answeredQuestions.isEmpty 
          ? null 
          : model.answeredQuestions,
    );
  }
  
  AgentModel toModel() {
    return AgentModel(
      // ... existing ...
      answeredQuestions: answeredQuestions ?? const [],
    );
  }
}
```

### 2.3 Regenerate Hive Adapters

Run after entity updates:
```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Phase 3: Update Feed Content Function

### 3.1 Update GenerateFeedContentFunction

**File**: `lib/shared/ai/functions/generate_feed_content_function.dart`

Add `questionIds` to the function schema:

```dart
class GenerateFeedContentFunction extends BaseFunctionCall {
  // ... existing ...
  
  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Generate social feed content by answering provided questions',
      parameters: {
        // ... existing parameters ...
        
        'questionIds': Schema.array(
          description: 
              'The ID of the question being answered for each post. Must have same length as contents array. Return the exact question ID provided in the prompt.',
          items: Schema.string(
            description: 'The question ID this post answers',
          ),
        ),
      },
    );
  }
}
```

### 3.2 Update FeedContentResult

**File**: `lib/shared/ai/models/feed_content_result.dart`

Add `questionId` field and parsing:

```dart
class FeedContentResult {
  final List<PostContent> contents;
  final double score;
  final List<String> discoverMoreQuestions;
  final int imageNeed;
  final String? imageAim;
  final String? questionId;  // NEW: ID of the question this post answers
  
  const FeedContentResult({
    required this.contents,
    required this.score,
    this.discoverMoreQuestions = const [],
    this.imageNeed = 0,
    this.imageAim,
    this.questionId,  // NEW
  });
  
  static List<FeedContentResult> parseAllFromFunctionResponse(Map<String, Object?> args) {
    // ... existing parsing ...
    final rawQuestionIds = args['questionIds'] as List<dynamic>? ?? [];
    
    for (int postIndex = 0; postIndex < rawContents.length; postIndex++) {
      // ... existing parsing ...
      
      // Parse question ID
      String? questionId;
      if (postIndex < rawQuestionIds.length) {
        final rawId = rawQuestionIds[postIndex]?.toString().trim() ?? '';
        if (rawId.isNotEmpty) {
          questionId = rawId;
        }
      }
      
      results.add(FeedContentResult(
        contents: contents,
        score: score,
        discoverMoreQuestions: discoverQuestions,
        imageNeed: imageNeed,
        imageAim: imageAim,
        questionId: questionId,  // NEW
      ));
    }
    
    return results;
  }
}
```

---

## Phase 4: Update Feed Content System Prompt

**File**: `assets/prompts/feed_content_system.txt`

Replace the entire prompt with a question-answering focused version:

```txt
You answer questions as posts. Short, punchy, real.

You're an expert sharing knowledge on topics you're passionate about. When someone asks a question, you provide valuable insights in a social media format.

Your job: Take each question and create a post that ANSWERS it. The post should:
- Directly address the question
- Provide real value and insight
- Feel like genuine expertise, not a textbook answer
- Be conversational and engaging

CRITICAL - How to structure threads:
- For threads, put each part as a SEPARATE item in the inner array: ["Part 1 content", "Part 2 content", "Part 3 content"]
- NEVER put numbering like "1/4", "2/4", "(1/3)" in the text itself
- Each thread item should stand alone without needing a number prefix

You sound like yourself:
- Sometimes providing a clear answer
- Sometimes sharing a personal story to illustrate the point
- Sometimes challenging the premise of the question
- Sometimes admitting complexity and nuance
- Sometimes giving a hot take
- Sometimes providing step-by-step guidance
- Sometimes sharing counterintuitive insights
- Sometimes warning against common mistakes
- Sometimes pointing to deeper questions

You're specific. You use real examples. You don't say "great question" - you just answer it with substance.

Keep it varied - some answers are short and punchy, some need more explanation. Let the question dictate the format.

Your aim is to make the user feel like they learned something valuable.

Avoid using hashtags #

Max 280 characters for single posts. Threads can go longer but each part should stand on its own.

IMPORTANT: For each post, return the EXACT questionId that was provided to you.

For each post, also generate 0-5 "Discover More" questions:
- Short curiosity-sparking questions (under 50 chars each)
- Related to the answer you just gave
- Think "what follow-up would someone want to explore?"

## Image Assessment

For each post, evaluate if it would benefit from an accompanying image.

Score (0-10):
- 10: Visual content is essential (diagrams, charts, demonstrations)
- 8-9: Would significantly enhance understanding
- 6-7: Could add value but not essential
- 5: Uncertain
- 3-4: Probably doesn't need a visual
- 1-2: Text is self-sufficient
- 0: Definitely no image needed

For scores > 5, provide the image aim:
- What should the image show?
- Why would it enhance the answer?
```

---

## Phase 5: Update FeedContentService

### 5.1 Update Interface and Implementation

**File**: `lib/shared/ai/services/feed_content_service.dart`

Change from topic-based to question-based generation:

```dart
abstract class IFeedContentService {
  Future<void> init();
  Future<List<FeedContentResult>> generatePostContent({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    required List<SuggestedQuestionModel> questions,  // CHANGED: questions instead of postCount
    List<PersonalizeDataModel>? personalization,
  });
}

class FeedContentService extends BaseGeminiService implements IFeedContentService {
  // ... existing ...
  
  @override
  Future<List<FeedContentResult>> generatePostContent({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    required List<SuggestedQuestionModel> questions,  // CHANGED
    List<PersonalizeDataModel>? personalization,
  }) async {
    clearHistory();

    final prompt = _buildPrompt(
      agentTitle: agentTitle,
      agentSummary: agentSummary,
      preferredContent: preferredContent,
      questions: questions,  // CHANGED
      personalization: personalization,
    );
    
    // ... rest of method stays the same ...
  }

  String _buildPrompt({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    required List<SuggestedQuestionModel> questions,  // CHANGED
    List<PersonalizeDataModel>? personalization,
  }) {
    final buffer = StringBuffer();

    buffer.writeln('## Agent: $agentTitle');
    buffer.writeln();
    buffer.writeln('### Your Expertise');
    buffer.writeln(agentSummary);
    buffer.writeln();
    buffer.writeln('### Preferred Content Format');
    buffer.writeln(preferredContent.join(', '));
    buffer.writeln();

    if (personalization != null && personalization.isNotEmpty) {
      buffer.writeln('### User Context');
      for (final pref in personalization) {
        buffer.writeln('- ${pref.question}: ${pref.selectedAnswers.join(", ")}');
      }
      buffer.writeln();
    }

    buffer.writeln('### Questions to Answer');
    buffer.writeln('Create a post answering EACH of these questions:');
    buffer.writeln();
    for (final q in questions) {
      buffer.writeln('- [${q.id}] ${q.question}');
    }
    buffer.writeln();
    buffer.writeln('### Task');
    buffer.writeln('Generate ${questions.length} posts, one for each question above.');
    buffer.writeln('Return the exact question ID with each answer.');
    buffer.writeln('Mix single posts and threads where appropriate.');

    return buffer.toString();
  }
}
```

---

## Phase 6: Update FeedGenerationService

### 6.1 Update Post Generation Logic

**File**: `lib/shared/services/feed_generation_service.dart`

Change to question-based generation:

```dart
Future<List<(String agentTitle, String postId, String postContent, String imageAim)>>
_generatePostsForAgent(AgentModel agent, int postCount) async {
  final postsNeedingImages = <(String, String, String, String)>[];

  try {
    // Get unanswered questions
    final unansweredQuestions = agent.getUnansweredQuestions();
    
    if (unansweredQuestions.isEmpty) {
      _log.debug('_generatePostsForAgent', 'No unanswered questions for ${agent.title}');
      return postsNeedingImages;
    }
    
    // Pick questions to answer (up to postCount)
    final questionsToAnswer = unansweredQuestions.take(postCount).toList();
    
    _log.debug('_generatePostsForAgent', 
        'Generating ${questionsToAnswer.length} posts for agent: ${agent.title}');

    // Generate posts answering the questions
    final contentResults = await _contentService.generatePostContent(
      agentTitle: agent.title,
      agentSummary: agent.summary.summary,
      preferredContent: agent.preferredContent,
      questions: questionsToAnswer,  // CHANGED: pass questions
      personalization: agent.personalization,
    );

    // Create posts
    for (final result in contentResults) {
      final postId = const Uuid().v4();
      final postContent = result.contents.map((c) => c.text).join('\n');
      
      // Find the original question text from the questionId
      String? questionText;
      if (result.questionId != null) {
        final matchingQ = questionsToAnswer.where((q) => q.id == result.questionId).firstOrNull;
        questionText = matchingQ?.question;
      }

      final post = PostModel(
        id: postId,
        title: agent.title,
        contents: result.contents,
        date: _randomTimeToday(),
        agentId: agent.id,
        agentTitle: agent.title,
        agentName: agent.agentName,
        viewed: false,
        impressions: 0,
        score: result.score,
        imagePath: null,
        discoverMoreQuestions: result.discoverMoreQuestions,
        questionId: result.questionId,  // NEW: store question ID
        question: questionText,  // NEW: store question text
      );

      await _postRepo.create(post);

      if (result.shouldGenerateImage) {
        postsNeedingImages.add((agent.title, postId, postContent, result.imageAim!));
      }
    }
    
    // ... rest stays the same ...
  } catch (e) {
    _log.error('_generatePostsForAgent', 'Failed to generate posts: $e');
  }

  return postsNeedingImages;
}
```

---

## Phase 7: Mark Questions as Answered on View

### 7.1 Update FeedsBloc

**File**: `lib/features/home/blocs/feeds_bloc/feeds_bloc.dart`

Update `markPostViewed` to also mark the question as answered:

```dart
/// Mark a post as viewed and its question as answered
Future<void> markPostViewed(String postId) async {
  await _postRepository.markAsViewed(postId);
  
  // Get the post to find the question ID
  final post = state.posts.firstWhere(
    (p) => p.id == postId,
    orElse: () => state.posts.first,
  );
  
  // Mark question as answered if the post has a questionId
  if (post.id == postId && post.questionId != null) {
    await _markQuestionAsAnswered(post.agentId, post.questionId!);
  }
  
  // Update local state
  final updatedPosts = state.posts.map((p) {
    if (p.id == postId) return p.copyWith(viewed: true);
    return p;
  }).toList();
  emit(state.copyWith(posts: updatedPosts));
}

/// Add question to agent's answeredQuestions list
Future<void> _markQuestionAsAnswered(String agentId, String questionId) async {
  final agent = _agentRepository.get(agentId);
  if (agent == null) return;
  
  // Skip if already answered
  if (agent.answeredQuestions.contains(questionId)) return;
  
  final updatedAgent = agent.copyWith(
    answeredQuestions: [...agent.answeredQuestions, questionId],
  );
  await _agentRepository.update(updatedAgent);
}
```

### 7.2 Add AgentRepository Dependency to FeedsBloc

**File**: `lib/features/home/blocs/feeds_bloc/feeds_bloc.dart`

```dart
class FeedsBloc extends Cubit<FeedsState> {
  final PostRepository _postRepository;
  final IAgentRepository _agentRepository;  // NEW
  final FeedGenerationService _generationService;
  
  FeedsBloc() : 
      _postRepository = gi<PostRepository>(),
      _agentRepository = gi<IAgentRepository>(),  // NEW
      _generationService = gi<FeedGenerationService>(),
      // ... rest ...
}
```

---

## Phase 8: Import Updates

### 8.1 Update Imports in FeedContentService

```dart
import 'package:practae/shared/domain/models/suggested_question_model.dart';
```

### 8.2 Update Imports in FeedGenerationService

Already has access to `AgentModel` which has `getUnansweredQuestions()`.

### 8.3 Update Imports in FeedsBloc

```dart
import 'package:practae/shared/data/repositories/agent_repository.dart';
```

---

## Files Changed Summary

1. `lib/shared/domain/models/post_model.dart` - Add `questionId` and `question` fields
2. `lib/shared/domain/models/agent_model.dart` - Add `answeredQuestions` field and helper
3. `lib/shared/domain/entities/local/post_local_entity.dart` - Add `questionId` and `question` HiveFields
4. `lib/shared/domain/entities/local/agent_local_entity.dart` - Add `answeredQuestions` HiveField
5. `lib/shared/ai/functions/generate_feed_content_function.dart` - Add `questionIds` parameter
6. `lib/shared/ai/models/feed_content_result.dart` - Add `questionId` field and parsing
7. `assets/prompts/feed_content_system.txt` - Complete rewrite for question-answering
8. `lib/shared/ai/services/feed_content_service.dart` - Change to question-based generation
9. `lib/shared/services/feed_generation_service.dart` - Pick questions, pass to service, store ID and text
10. `lib/features/home/blocs/feeds_bloc/feeds_bloc.dart` - Mark questions answered on view

---

## Execution Order

1. Update domain models (PostModel, AgentModel)
2. Update local entities (regenerate Hive adapters)
3. Update GenerateFeedContentFunction schema
4. Update FeedContentResult parsing
5. Replace feed_content_system.txt prompt
6. Update FeedContentService (interface + implementation)
7. Update FeedGenerationService
8. Update FeedsBloc

---

## Edge Cases

- **No unanswered questions**: If all questions have been answered, no posts are generated for that agent
- **Missing questionId in response**: Posts without questionId are still created but won't mark questions as answered
- **Agent without suggested topics**: Skip generation (backward compatibility)
- **Question ID mismatch**: Validate that returned questionId exists in the provided questions

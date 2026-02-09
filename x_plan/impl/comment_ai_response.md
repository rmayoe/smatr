# Comment AI Response Feature

## Overview

When a user submits a comment on a post, the system will send both the **post content** and the **user's comment** to an AI service. The AI will generate a helpful, clear, and simple response - especially useful when the comment is a question. The AI response is displayed immediately after the user's comment in the comments list.

## Key Requirements

- No word limit on AI responses
- AI explains simply for user understanding
- Works for any type of comment (questions, opinions, feedback, etc.)
- Response appears as an "AI" comment in the thread

---

## Files to Create

### 1. `lib/shared/ai/services/comment_response_service.dart`
New AI service for generating responses to comments.

### 2. `assets/prompts/comment_response_system.txt`
System prompt for the comment AI.

---

## Files to Modify

### 3. `lib/shared/domain/models/post_comment_model.dart`
Add `isAiResponse` field to distinguish AI comments from user comments.

### 4. `lib/shared/domain/entities/local/post_comment_local_entity.dart`
Add `isAiResponse` field for local storage.

### 5. `lib/shared/data/repositories/post_interaction_repository.dart`
Integrate AI service call when adding comments.

### 6. `lib/di.dart`
Register the new `CommentResponseService`.

### 7. `lib/features/home/widgets/comment_sheet.dart`
Update UI to show AI responses with distinct styling.

### 8. `lib/features/home/blocs/post_interaction_cubit/post_interaction_cubit.dart`
Handle loading state for AI response generation.

### 9. `lib/features/home/blocs/post_interaction_cubit/post_interaction_state.dart`
Add `isGeneratingAiResponse` state field.

---

## Pseudo Code

### 1. `assets/prompts/comment_response_system.txt`

```text
You are a helpful AI assistant responding to comments on educational posts.

Your role:
- Read the original post content carefully
- Understand the user's comment (often a question)
- Provide a clear, simple, and helpful response
- Explain concepts in a way anyone can understand
- Be conversational and friendly
- Use examples when helpful
- No word limit - explain as thoroughly as needed

Guidelines:
- If the comment is a question: answer it directly and simply
- If the comment is an opinion: acknowledge it and add value
- If the comment is confusion: clarify patiently
- If the comment is feedback: respond thoughtfully
- Always relate your response back to the post content when relevant
- Use simple language, avoid jargon
- Break down complex ideas into digestible parts
- Be encouraging and supportive
```

### 2. `lib/shared/ai/services/comment_response_service.dart`

```dart
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('CommentResponseService');

/// Interface for CommentResponseService
abstract class ICommentResponseService {
  Future<void> init();
  Future<String> generateResponse({
    required String postTitle,
    required String postContent,
    required String userComment,
  });
}

/// AI service for generating responses to user comments
class CommentResponseService extends BaseGeminiService implements ICommentResponseService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [];

  @override
  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/comment_response_system.txt');
    await initialize(systemPromptText: systemPrompt);
  }

  @override
  Future<String> generateResponse({
    required String postTitle,
    required String postContent,
    required String userComment,
  }) async {
    clearHistory();

    final prompt = '''
Post Title: $postTitle

Post Content:
$postContent

User's Comment:
$userComment

Please provide a helpful response to this comment.
''';

    _log.debug('generateResponse', 'Generating response for comment on post: $postTitle');

    final completer = Completer<String>();
    
    late StreamSubscription<GeminiResponse> subscription;
    subscription = responseStream.listen(
      (response) {
        if (response.text != null && response.text!.isNotEmpty) {
          if (!completer.isCompleted) {
            completer.complete(response.text);
          }
          subscription.cancel();
        }
      },
      onError: (error) {
        _log.error('generateResponse', 'Stream error: $error');
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
    );

    await sendMessage(prompt);
    
    return completer.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        subscription.cancel();
        throw TimeoutException('AI response generation timed out');
      },
    );
  }
}
```

### 3. `lib/shared/domain/models/post_comment_model.dart` (MODIFY)

```dart
// Add to PostCommentModel class:
final bool isAiResponse;  // New field

// Update constructor:
const PostCommentModel({
  ...existing fields...,
  this.isAiResponse = false,  // Add with default
});

// Update copyWith:
bool? isAiResponse,
...
isAiResponse: isAiResponse ?? this.isAiResponse,

// Update props:
@override
List<Object?> get props => [
  ...existing...,
  isAiResponse,
];
```

### 4. `lib/shared/domain/entities/local/post_comment_local_entity.dart` (MODIFY)

```dart
// Add to entity class (NULLABLE for backward compatibility with existing data):
@HiveField(6)
final bool? isAiResponse;

// Update constructor with default:
this.isAiResponse,  // Nullable, no default needed

// Update fromModel:
isAiResponse: model.isAiResponse,

// Update toModel (handle null with default false):
isAiResponse: isAiResponse ?? false,
```

### 5. `lib/shared/data/repositories/post_interaction_repository.dart` (MODIFY)

```dart
// Add import:
import 'package:practae/shared/ai/services/comment_response_service.dart';

// Add field:
final ICommentResponseService _commentAiService;

// Update constructor:
PostInteractionRepository(
  this._commentsBox, 
  this._postRepository, 
  this._auth,
  this._commentAiService,  // Add
);

// Update init():
final commentAiService = gi<ICommentResponseService>();
return PostInteractionRepository(commentsBox, postRepository, authService, commentAiService);

// Update addComment to return AI response:
Future<(PostModel, PostCommentModel?)> addComment(String postId, String text) async {
  // 1. Create user comment (existing logic)
  final comment = PostCommentModel(...);
  await _commentsBox.create(...);
  
  // 2. Get post for AI context
  final post = _postRepository.get(postId);
  if (post == null) throw Exception('Post not found');
  
  // 3. Generate AI response
  PostCommentModel? aiComment;
  try {
    final postContent = post.contents.map((c) => c.text).join('\n\n');
    final aiResponse = await _commentAiService.generateResponse(
      postTitle: post.title,
      postContent: postContent,
      userComment: text,
    );
    
    aiComment = PostCommentModel(
      id: const Uuid().v4(),
      postId: postId,
      userId: 'practae-ai',
      userName: 'Practae AI',
      text: aiResponse,
      createdAt: DateTime.now(),
      isAiResponse: true,
    );
    
    await _commentsBox.create(aiComment.id, PostCommentLocalEntity.fromModel(aiComment));
  } catch (e) {
    // Log error but don't fail - user comment was already saved
    _log.error('addComment', 'Failed to generate AI response: $e');
  }
  
  // 4. Update comment count (+1 for user, +1 for AI if generated)
  final commentIncrement = aiComment != null ? 2 : 1;
  final updated = post.copyWith(commentCount: post.commentCount + commentIncrement);
  await _postRepository.update(updated);
  
  return (updated, aiComment);
}
```

### 6. `lib/di.dart` (MODIFY)

```dart
// Add import:
import 'package:practae/shared/ai/services/comment_response_service.dart';

// Add registration (after other AI services):
gi.registerSingletonAsync<ICommentResponseService>(() async {
  final service = CommentResponseService();
  await service.init();
  return service;
});

// Update PostInteractionRepository init to depend on ICommentResponseService:
gi.registerSingletonAsync<PostInteractionRepository>(
  () => PostInteractionRepository.init(),
  dependsOn: [PostRepository, ICommentResponseService],  // Add dependency
);
```

### 7. `lib/features/home/blocs/post_interaction_cubit/post_interaction_state.dart` (MODIFY)

```dart
// Add field:
final bool isGeneratingAiResponse;

// Update constructor:
const PostInteractionState({
  ...existing...,
  this.isGeneratingAiResponse = false,
});

// Update copyWith:
bool? isGeneratingAiResponse,
...
isGeneratingAiResponse: isGeneratingAiResponse ?? this.isGeneratingAiResponse,

// Update props:
@override
List<Object?> get props => [
  ...existing...,
  isGeneratingAiResponse,
];
```

### 8. `lib/features/home/blocs/post_interaction_cubit/post_interaction_cubit.dart` (MODIFY)

```dart
// Update addComment method:
Future<void> addComment(String postId, String text) async {
  if (text.trim().isEmpty) return;

  try {
    // Show AI generating state
    emit(state.copyWith(isGeneratingAiResponse: true));
    
    final (updated, aiComment) = await _repository.addComment(postId, text);

    // Reload comments to include both user and AI comment
    final comments = _repository.getComments(postId);

    emit(state.copyWith(
      postUpdates: {...state.postUpdates, postId: updated},
      comments: {...state.comments, postId: comments},
      isGeneratingAiResponse: false,
    ));
  } catch (e) {
    emit(state.copyWith(error: e.toString(), isGeneratingAiResponse: false));
  }
}
```

### 9. `lib/features/home/widgets/comment_sheet.dart` (MODIFY)

```dart
// Update _CommentItem to show AI styling:
class _CommentItem extends StatelessWidget {
  final PostCommentModel comment;

  const _CommentItem({required this.comment});

  @override
  Widget build(BuildContext context) {
    final isAi = comment.isAiResponse;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: isAi ? const EdgeInsets.all(12) : EdgeInsets.zero,
      decoration: isAi
          ? BoxDecoration(
              color: AppColors.coral.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.coral.withOpacity(0.2)),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar - AI gets special icon
          if (isAi)
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.coral, AppColors.coral.withOpacity(0.7)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
            )
          else
            CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage(
                'https://i.pravatar.cc/150?u=${comment.userId.hashCode}',
              ),
            ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.userName,
                      style: AppFonts.bodySmall().copyWith(
                        fontWeight: FontWeight.w600,
                        color: isAi ? AppColors.coral : null,
                      ),
                    ),
                    if (isAi) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.coral,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'AI',
                          style: AppFonts.bodyXS(color: Colors.white),
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Text(
                      _formatTimeAgo(comment.createdAt),
                      style: AppFonts.bodyXS(color: AppColors.text02),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.text,
                  style: AppFonts.bodySmall(color: AppColors.text01),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // ... existing _formatTimeAgo method
}

// Add loading indicator in CommentSheet build:
// After comments list, before input field, show AI generating indicator:
if (state.isGeneratingAiResponse)
  Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.coral,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'AI is thinking...',
          style: AppFonts.bodySmall(color: AppColors.text02),
        ),
      ],
    ),
  ),
```

---

## Expected Behavior

1. User opens comment sheet on a post
2. User types and submits a comment
3. Comment appears immediately in the list
4. "AI is thinking..." indicator shows
5. AI response appears below user's comment with distinct coral styling
6. AI badge shows next to "Practae AI" username
7. Both comments persist in local storage

## Edge Cases

- **AI timeout**: User comment saved, AI response skipped silently
- **Empty comment**: Ignored (no action)
- **AI error**: Logged but doesn't affect user experience
- **Long AI response**: No truncation, full response shown

---

## File Summary

| File | Action |
|------|--------|
| `assets/prompts/comment_response_system.txt` | CREATE |
| `lib/shared/ai/services/comment_response_service.dart` | CREATE |
| `lib/shared/domain/models/post_comment_model.dart` | MODIFY |
| `lib/shared/domain/entities/local/post_comment_local_entity.dart` | MODIFY |
| `lib/shared/data/repositories/post_interaction_repository.dart` | MODIFY |
| `lib/di.dart` | MODIFY |
| `lib/features/home/blocs/post_interaction_cubit/post_interaction_state.dart` | MODIFY |
| `lib/features/home/blocs/post_interaction_cubit/post_interaction_cubit.dart` | MODIFY |
| `lib/features/home/widgets/comment_sheet.dart` | MODIFY |

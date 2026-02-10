# Agent Suggested Topics Feature

## Overview

Refactor the agent creation flow to generate 20 suggested topics (based on personalized output) with 20 interesting "wow" questions under each topic. These are stored on the AgentModel and Hive for persistence.

## Data Structure

```dart
// SuggestedQuestion: Individual question within a topic
class SuggestedQuestion {
  final String id;
  final String question;
}

// SuggestedTopic: Topic with list of questions
class SuggestedTopic {
  final String id;
  final String topic;
  final List<SuggestedQuestion> questions;
}

// On AgentModel:
final List<SuggestedTopic>? suggestedTopics; // nullable for backward compatibility
final SuggestedQuestion? currentQuestion; // defaults to first question in first topic
```

## Files to Create/Modify

### 1. Create New Models

**File: `lib/shared/domain/models/suggested_question_model.dart`**

```dart
import 'package:equatable/equatable.dart';

class SuggestedQuestionModel with EquatableMixin {
  final String id;
  final String question;

  const SuggestedQuestionModel({
    required this.id,
    required this.question,
  });

  // ... copyWith, toJson, fromJson, props
}
```

**File: `lib/shared/domain/models/suggested_topic_model.dart`**

```dart
import 'package:equatable/equatable.dart';
import 'suggested_question_model.dart';

class SuggestedTopicModel with EquatableMixin {
  final String id;
  final String topic;
  final List<SuggestedQuestionModel> questions;

  const SuggestedTopicModel({
    required this.id,
    required this.topic,
    required this.questions,
  });

  // ... copyWith, toJson, fromJson, props
}
```

### 2. Create Hive Local Entities

**File: `lib/shared/domain/entities/local/suggested_question_local_entity.dart`**

```dart
import 'package:hive/hive.dart';
part 'suggested_question_local_entity.g.dart';

@HiveType(typeId: XX) // Use next available typeId
class SuggestedQuestionLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String question;

  // ... fromModel, toModel
}
```

**File: `lib/shared/domain/entities/local/suggested_topic_local_entity.dart`**

```dart
import 'package:hive/hive.dart';
part 'suggested_topic_local_entity.g.dart';

@HiveType(typeId: XX) // Use next available typeId
class SuggestedTopicLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String topic;

  @HiveField(2)
  final List<SuggestedQuestionLocalEntity> questions;

  // ... fromModel, toModel
}
```

### 3. Update AgentModel

**File: `lib/shared/domain/models/agent_model.dart`**

```dart
// Add imports
import 'suggested_topic_model.dart';
import 'suggested_question_model.dart';

class AgentModel with EquatableMixin {
  // ... existing fields

  // NEW FIELDS - nullable for backward compatibility
  final List<SuggestedTopicModel>? suggestedTopics;
  final SuggestedQuestionModel? currentQuestion;

  const AgentModel({
    // ... existing params
    this.suggestedTopics,
    this.currentQuestion,
  });

  // Update copyWith
  AgentModel copyWith({
    // ... existing params
    List<SuggestedTopicModel>? suggestedTopics,
    SuggestedQuestionModel? currentQuestion,
  }) {
    return AgentModel(
      // ...
      suggestedTopics: suggestedTopics ?? this.suggestedTopics,
      currentQuestion: currentQuestion ?? this.currentQuestion,
    );
  }

  // Update props
  @override
  List<Object?> get props => [
    // ... existing
    suggestedTopics,
    currentQuestion,
  ];
}
```

### 4. Update AgentLocalEntity (Hive)

**File: `lib/shared/domain/entities/local/agent_local_entity.dart`**

```dart
// Add imports
import 'suggested_topic_local_entity.dart';
import 'suggested_question_local_entity.dart';

class AgentLocalEntity {
  // ... existing fields

  // NEW FIELDS - nullable for backward compatibility
  @HiveField(9) // Next available field index
  final List<SuggestedTopicLocalEntity>? suggestedTopics;

  @HiveField(10)
  final SuggestedQuestionLocalEntity? currentQuestion;

  AgentLocalEntity({
    // ... existing
    this.suggestedTopics,
    this.currentQuestion,
  });

  // Update fromModel
  factory AgentLocalEntity.fromModel(AgentModel model) {
    return AgentLocalEntity(
      // ...existing
      suggestedTopics: model.suggestedTopics
          ?.map((t) => SuggestedTopicLocalEntity.fromModel(t))
          .toList(),
      currentQuestion: model.currentQuestion != null
          ? SuggestedQuestionLocalEntity.fromModel(model.currentQuestion!)
          : null,
    );
  }

  // Update toModel
  AgentModel toModel() {
    return AgentModel(
      // ...existing
      suggestedTopics: suggestedTopics?.map((t) => t.toModel()).toList(),
      currentQuestion: currentQuestion?.toModel(),
    );
  }
}
```

### 5. Create New AI Function for Generating Topics

**File: `lib/shared/ai/functions/generate_suggested_topics_function.dart`**

```dart
import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';

class GenerateSuggestedTopicsFunction extends BaseFunctionCall {
  GenerateSuggestedTopicsFunction() : super('generate_suggested_topics', isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Generate 20 suggested topics with 20 wow-factor questions each based on user personalization',
      parameters: {
        'topics': Schema.array(
          description: '20 suggested topics derived from personalization data',
          items: Schema.object(
            properties: {
              'id': Schema.string(description: 'Unique topic ID'),
              'topic': Schema.string(description: 'Topic name/title'),
              'questions': Schema.array(
                description: '20 interesting wow-factor questions for this topic',
                items: Schema.object(
                  properties: {
                    'id': Schema.string(description: 'Unique question ID'),
                    'question': Schema.string(
                      description: 'An interesting wow-factor question that sparks curiosity',
                    ),
                  },
                ),
              ),
            },
          ),
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    return {
      'action': 'generate_suggested_topics',
      'topics': args['topics'],
    };
  }
}
```

### 6. Create Suggested Topics Service

**File: `lib/shared/ai/services/suggested_topics_service.dart`**

```dart
import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/functions/generate_suggested_topics_function.dart';

class SuggestedTopicsService extends BaseGeminiService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [GenerateSuggestedTopicsFunction()];

  Future<void> init() async {
    // Load system prompt (create new prompt or reuse existing)
    await initialize(
      systemPromptText: _buildSystemPrompt(),
      modelName: 'models/gemini-2.5-flash',
      onlyFunctionCalls: true,
    );
  }

  String _buildSystemPrompt() {
    return '''
You generate suggested learning topics and wow-factor questions based on user personalization data.

For each topic, generate questions that:
- Spark curiosity and make users want to learn more
- Are thought-provoking and interesting
- Cover different aspects of the topic
- Range from fundamental to advanced concepts
- Include counter-intuitive facts, surprising connections, or mind-bending ideas

Call generate_suggested_topics with 20 topics and 20 questions per topic.
''';
  }

  /// Generate suggested topics based on personalization data
  Future<void> generateTopics(List<String> preferences, String mainTopic) async {
    final prompt = '''
Based on these user preferences: ${preferences.join(', ')}
And main topic: $mainTopic

Generate 20 interesting sub-topics and 20 wow-factor questions per topic.
''';
    await sendMessage(prompt);
  }
}
```

### 7. Update Agent Creation Cubit

**File: `lib/features/agent/logic/agent_creation_cubit.dart`**

```dart
// Add to imports
import 'package:practae/shared/ai/services/suggested_topics_service.dart';
import 'package:practae/shared/domain/models/suggested_topic_model.dart';
import 'package:practae/shared/domain/models/suggested_question_model.dart';

// Add to AgentCreationState
final List<SuggestedTopicModel>? suggestedTopics;
final SuggestedQuestionModel? currentQuestion;
final bool isSuggestedTopicsLoading;

// Add to AgentCreationCubit
final SuggestedTopicsService _suggestedTopicsService;

// In initialize(), add listener for generate_suggested_topics function call

// After persona generation completes, call:
Future<void> _generateSuggestedTopics() async {
  emit(state.copyWith(isSuggestedTopicsLoading: true));
  
  await _suggestedTopicsService.generateTopics(
    getAllPreferences(),
    state.topic,
  );
}

// Handle response in _handleSuggestedTopicsResponse
void _handleSuggestedTopicsResponse(response) {
  final topics = ... // Parse from function call
  
  // Set currentQuestion to first question of first topic
  final currentQuestion = topics.isNotEmpty && topics[0].questions.isNotEmpty
      ? topics[0].questions[0]
      : null;
  
  emit(state.copyWith(
    suggestedTopics: topics,
    currentQuestion: currentQuestion,
    isSuggestedTopicsLoading: false,
  ));
}

// Update createAgent() to include suggestedTopics and currentQuestion
final agent = AgentModel(
  // ... existing
  suggestedTopics: state.suggestedTopics,
  currentQuestion: state.currentQuestion,
);
```

### 8. Register Services in DI

**File: `lib/di.dart`**

```dart
// Add registration for SuggestedTopicsService
gi.registerLazySingleton<SuggestedTopicsService>(() => SuggestedTopicsService());
```

### 9. Register Hive Adapters

**File: `lib/main.dart` or wherever Hive adapters are registered**

```dart
Hive.registerAdapter(SuggestedQuestionLocalEntityAdapter());
Hive.registerAdapter(SuggestedTopicLocalEntityAdapter());
```

## Execution Order

1. Create `SuggestedQuestionModel` and `SuggestedTopicModel` in models folder
2. Create `SuggestedQuestionLocalEntity` and `SuggestedTopicLocalEntity` in entities/local folder
3. Run `flutter pub run build_runner build` to generate Hive adapters
4. Update `AgentModel` with new nullable fields
5. Update `AgentLocalEntity` with new HiveFields (9 and 10)
6. Run build_runner again to regenerate agent_local_entity.g.dart
7. Create `GenerateSuggestedTopicsFunction`
8. Create `SuggestedTopicsService`
9. Update `AgentCreationCubit` to call service after persona generation
10. Register adapters and services in DI and Hive setup
11. Test backward compatibility with existing agents

## Backward Compatibility Notes

- All new fields are nullable (`?`)
- HiveFields use new indices (9, 10) that don't conflict with existing data
- Existing agents will have `null` for `suggestedTopics` and `currentQuestion`
- UI should handle null gracefully with fallbacks

## Expected Behavior

1. User submits topic for agent creation
2. Agent goes through personalization questions
3. After persona is generated, `SuggestedTopicsService` is called
4. Service calls AI with personalization data to generate 20 topics × 20 questions
5. Results are stored in state and persisted to Hive when agent is created
6. `currentQuestion` defaults to first question of first topic

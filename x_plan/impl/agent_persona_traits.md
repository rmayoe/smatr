# Agent Persona Traits Screen Implementation Plan

## Overview

Replace the current `AgentReadyScreen` with a new **Agent Persona Traits Screen** that displays AI-generated persona details (editable by the user). A new AI service generates the persona in the background after the user completes the Agent Start Screen.

**Key Feature**: The profile picture is a **real AI-generated image** using `gemini-2.5-flash-image` model with image output enabled (similar to `ImagePostService`).

**NEW: Fallback Unsplash Image**: The AI also generates an Unsplash image URL as a fallback profile picture. This URL is used when the AI-generated image is unavailable or fails to load.

**Profile Image Usage**: The agent profile image (AI-generated + Unsplash fallback) is displayed in:
- Agent Persona Screen during creation
- Agent Cards in the Agents Screen
- Post Cards in the Feed Screen (agent avatar)

## Architecture

```
AgentStartScreen (topic submitted)
    │
    ├── Trigger existing AgentCreationService (questions, name, title) [awaited]
    │
    └── Trigger NEW AgentPersonaService (persona, username, profile image) [NOT awaited - fire & forget]
             │
             ├── Step 1: Generate text (username, description, image type hint)
             │
             └── Step 2: Generate actual profile picture image (Uint8List)
             ▼
AgentOptionsScreen(s) → questions flow
             │
             ▼
AgentPersonaScreen (replaces AgentReadyScreen)
    - Shows generated persona details (or loading state if not ready)
    - Profile Picture (AI-generated image, can regenerate)
    - Name (editable - social username style)
    - Persona description (editable)
    - "Create" button
```

## What the AI Service Generates

1. **Persona Description**: "A focused young professional who's a few steps ahead of you—practical, relatable, and straight to the point. They've been where you are, made the mistakes, and now help you learn faster with real-world insights and bite-sized lessons."

2. **Agent Username**: Social media style username (e.g., "@techie_mentor", "@fitness_guru_joe", "@stock_whisperer")

3. **Fallback Unsplash Image URL**: NEW - A curated Unsplash image URL matching the topic/persona. Examples:
   - Tech topic: `https://images.unsplash.com/photo-1531297484001-80022131f5a1?w=400`
   - Fitness topic: `https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400`
   - Finance topic: `https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=400`
   - The AI selects an appropriate Unsplash URL based on the topic

4. **Profile Picture Image**: A real AI-generated image (`Uint8List`) based on the persona type:
   - Real Human Photo - Professional looking person
   - Avatar / Cartoon Version - Illustrated character
   - Mascot or Character - Fun mascot design
   - Object or Interest-Based Image - Topic-related imagery
   - Abstract / Aesthetic Image - Modern artistic style

## Files to Create/Modify

### 1. Create: `lib/shared/ai/services/agent_persona_service.dart`

New AI service for generating persona traits with image output.

```dart
import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/services.dart';
import 'package:practae/shared/ai/base/base_gemini_service.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/ai/models/agent_persona_response.dart';
import 'package:practae/shared/utils/logg.dart';

const _log = AppLog('AgentPersonaService');

/// Service for generating agent persona with profile picture
class AgentPersonaService extends BaseGeminiService {
  @override
  List<BaseFunctionCall> get functionDeclarations => [];

  Future<void> init() async {
    final systemPrompt = await rootBundle.loadString('assets/prompts/agent_persona_system.txt');
    await initialize(
      systemPromptText: systemPrompt,
      modelName: 'gemini-2.5-flash-image',
      enableImageOutput: true,
    );
  }

  /// Generate persona traits + profile image for the agent
  /// Returns AgentPersonaResult with text fields and image bytes
  Future<AgentPersonaResult> generatePersona(String topic) async {
    clearHistory();
    
    final prompt = '''
Generate a persona for an AI agent about: $topic

Provide:
1. USERNAME: A catchy social media style username (like Twitter usernames)
2. PERSONA: A 2-3 sentence description of who this agent is
3. IMAGE: Generate a profile picture for this agent

Format your text response as:
USERNAME: [username here]
PERSONA: [description here]

Then generate a matching profile image.
''';

    _log.debug('generatePersona', 'Generating persona for: $topic');

    final completer = Completer<AgentPersonaResult>();
    late StreamSubscription<GeminiResponse> subscription;

    subscription = responseStream.listen(
      (response) {
        _log.debug('generatePersona', 'Received response with ${response.parts.length} parts');

        String? textContent;
        Uint8List? imageData;
        String? imageMimeType;

        for (final part in response.parts) {
          if (part is TextPart) {
            textContent = (textContent ?? '') + part.text;
          } else if (part is InlineDataPart) {
            imageData = part.bytes;
            imageMimeType = part.mimeType;
            _log.debug('generatePersona', 'Found image: ${part.mimeType}');
          }
        }

        // Fallback to response.text
        textContent ??= response.text;

        // Parse username and persona from text
        final parsed = _parseTextResponse(textContent ?? '');

        if (!completer.isCompleted) {
          completer.complete(AgentPersonaResult(
            username: parsed.username,
            personaDescription: parsed.personaDescription,
            profileImageData: imageData,
            profileImageMimeType: imageMimeType,
          ));
        }
        subscription.cancel();
      },
      onError: (error) {
        _log.error('generatePersona', 'Stream error: $error');
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
        subscription.cancel();
      },
    );

    try {
      await sendMessage(prompt);
    } catch (e) {
      _log.error('generatePersona', 'Failed to send message: $e');
      subscription.cancel();
      rethrow;
    }

    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {
        subscription.cancel();
        throw TimeoutException('Persona generation timed out');
      },
    );
  }

  /// Regenerate just the profile picture
  Future<Uint8List?> regenerateProfileImage(String topic, String personaDescription) async {
    clearHistory();

    final prompt = '''
Generate a profile picture for an AI agent:
Topic: $topic
Persona: $personaDescription

Generate a professional, appealing profile image that represents this agent.
''';

    final completer = Completer<Uint8List?>();
    late StreamSubscription<GeminiResponse> subscription;

    subscription = responseStream.listen(
      (response) {
        Uint8List? imageData;
        for (final part in response.parts) {
          if (part is InlineDataPart) {
            imageData = part.bytes;
            break;
          }
        }
        if (!completer.isCompleted) {
          completer.complete(imageData);
        }
        subscription.cancel();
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
      const Duration(seconds: 45),
      onTimeout: () {
        subscription.cancel();
        return null;
      },
    );
  }

  _ParsedPersona _parseTextResponse(String text) {
    String username = '';
    String personaDescription = '';

    // Parse USERNAME: and PERSONA: from response
    final usernameMatch = RegExp(r'USERNAME:\s*(.+?)(?:\n|PERSONA:|$)', caseSensitive: false).firstMatch(text);
    final personaMatch = RegExp(r'PERSONA:\s*(.+?)(?:\n\n|$)', caseSensitive: false, dotAll: true).firstMatch(text);

    if (usernameMatch != null) {
      username = usernameMatch.group(1)?.trim() ?? '';
    }
    if (personaMatch != null) {
      personaDescription = personaMatch.group(1)?.trim() ?? '';
    }

    // Fallback: if no structured format, use whole text as persona
    if (personaDescription.isEmpty && text.isNotEmpty) {
      personaDescription = text.trim();
    }

    return _ParsedPersona(username: username, personaDescription: personaDescription);
  }
}

class _ParsedPersona {
  final String username;
  final String personaDescription;
  const _ParsedPersona({required this.username, required this.personaDescription});
}
```

### 2. Create: `lib/shared/ai/models/agent_persona_response.dart`

Model for the persona response with image data.

```dart
import 'dart:typed_data';

/// Result of persona generation including profile image
class AgentPersonaResult {
  final String username;
  final String personaDescription;
  final Uint8List? profileImageData;
  final String? profileImageMimeType;

  const AgentPersonaResult({
    required this.username,
    required this.personaDescription,
    this.profileImageData,
    this.profileImageMimeType,
  });

  bool get hasImage => profileImageData != null && profileImageData!.isNotEmpty;
}
```

### 3. Create: `assets/prompts/agent_persona_system.txt`

System prompt for persona generation with image.

```text
You are a creative persona designer for AI agents. When given a topic, you create:

1. A catchy social media style username (like Twitter usernames - creative, memorable, without @ symbol)
2. A 2-3 sentence persona description that describes WHO this agent is - their personality, approach, and the value they provide
3. A profile picture that visually represents this agent

Persona examples:
- "A focused young professional who's a few steps ahead of you—practical, relatable, and straight to the point. They've been where you are, made the mistakes, and now help you learn faster with real-world insights and bite-sized lessons."
- "Your no-nonsense mentor who cuts through the noise. They break down complex topics into actionable steps, mixing humor with hard-earned wisdom."

For the profile image, create something that matches the persona:
- For professional topics: A friendly, approachable person or professional setting
- For creative topics: An artistic, colorful character or abstract design
- For technical topics: A modern, clean design with tech elements
- For lifestyle topics: A relatable, lifestyle-focused image

Always respond with USERNAME: and PERSONA: labels, then generate the image.
```

### 4. Modify: `lib/features/agent/logic/agent_creation_cubit.dart`

Add persona state with image data handling. Full changes below:

#### 4a. Add import at top of file:

```dart
import 'dart:typed_data';
import 'package:practae/shared/ai/services/agent_persona_service.dart';
```

#### 4b. Update AgentCreationState class - add new fields:

```dart
class AgentCreationState extends Equatable {
  final CubitStatus status;
  final int currentStep;
  final String topic;
  final String agentName;       // From AgentCreationService (used as display name)
  final String agentTitle;      // From AgentCreationService
  final List<AgentQuestion> questions;
  final int currentQuestionIndex;
  final List<String> currentOptions;
  final Set<int> selectedOptions;
  final List<List<String>> allSelections;
  final String? errorMessage;
  
  // NEW: Persona fields (from AgentPersonaService)
  final String? personaUsername;      // Social media style username (editable)
  final String? personaDescription;   // Agent persona description (editable)
  final Uint8List? profileImageData;  // AI-generated profile image bytes
  final String? profileImageMimeType; // Image MIME type (e.g., 'image/png')
  final bool isPersonaLoading;        // True while persona service is generating
  final bool isPersonaReady;          // True when persona generation complete
  final bool isRegeneratingImage;     // True while regenerating profile image

  const AgentCreationState({
    this.status = CubitStatus.initial,
    this.currentStep = 0,
    this.topic = '',
    this.agentName = '',
    this.agentTitle = '',
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.currentOptions = const [],
    this.selectedOptions = const {},
    this.allSelections = const [],
    this.errorMessage,
    // NEW defaults
    this.personaUsername,
    this.personaDescription,
    this.profileImageData,
    this.profileImageMimeType,
    this.isPersonaLoading = false,
    this.isPersonaReady = false,
    this.isRegeneratingImage = false,
  });

  // ... existing getters ...

  AgentCreationState copyWith({
    CubitStatus? status,
    int? currentStep,
    String? topic,
    String? agentName,
    String? agentTitle,
    List<AgentQuestion>? questions,
    int? currentQuestionIndex,
    List<String>? currentOptions,
    Set<int>? selectedOptions,
    List<List<String>>? allSelections,
    String? errorMessage,
    // NEW copyWith params
    String? personaUsername,
    String? personaDescription,
    Uint8List? profileImageData,
    String? profileImageMimeType,
    bool? isPersonaLoading,
    bool? isPersonaReady,
    bool? isRegeneratingImage,
  }) {
    return AgentCreationState(
      status: status ?? this.status,
      currentStep: currentStep ?? this.currentStep,
      topic: topic ?? this.topic,
      agentName: agentName ?? this.agentName,
      agentTitle: agentTitle ?? this.agentTitle,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      currentOptions: currentOptions ?? this.currentOptions,
      selectedOptions: selectedOptions ?? this.selectedOptions,
      allSelections: allSelections ?? this.allSelections,
      errorMessage: errorMessage,
      // NEW
      personaUsername: personaUsername ?? this.personaUsername,
      personaDescription: personaDescription ?? this.personaDescription,
      profileImageData: profileImageData ?? this.profileImageData,
      profileImageMimeType: profileImageMimeType ?? this.profileImageMimeType,
      isPersonaLoading: isPersonaLoading ?? this.isPersonaLoading,
      isPersonaReady: isPersonaReady ?? this.isPersonaReady,
      isRegeneratingImage: isRegeneratingImage ?? this.isRegeneratingImage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    currentStep,
    topic,
    agentName,
    agentTitle,
    questions,
    currentQuestionIndex,
    currentOptions,
    selectedOptions,
    allSelections,
    errorMessage,
    // NEW
    personaUsername,
    personaDescription,
    profileImageData,
    profileImageMimeType,
    isPersonaLoading,
    isPersonaReady,
    isRegeneratingImage,
  ];
}
```

#### 4c. Update AgentCreationCubit class:

```dart
class AgentCreationCubit extends Cubit<AgentCreationState> {
  final AgentCreationService _service;
  StreamSubscription<GeminiResponse>? _responseSubscription;
  
  // NEW: Persona service
  late AgentPersonaService _personaService;

  AgentCreationCubit(this._service) : super(const AgentCreationState());

  Future<void> initialize() async {
    await _service.init();
    _responseSubscription = _service.responseStream.listen(
      _handleResponse,
      onError: (error) {
        if (error is GeminiError) {
          emit(state.copyWith(status: CubitStatus.error, errorMessage: error.message));
        }
      },
    );
    
    // NEW: Initialize persona service
    _personaService = AgentPersonaService();
    await _personaService.init();
  }

  // ... existing _handleResponse ...

  /// Submit topic and get AI response with agent details and ALL questions
  Future<void> submitTopic(String topic) async {
    emit(state.copyWith(status: CubitStatus.loading, topic: topic));
    await _service.generateAgentFromTopic(topic);
    
    // NEW: Trigger persona generation in background (fire and forget)
    _triggerPersonaGeneration(topic);
  }

  // NEW: Fire and forget persona generation
  void _triggerPersonaGeneration(String topic) {
    emit(state.copyWith(isPersonaLoading: true));
    
    _personaService.generatePersona(topic).then((result) {
      if (!isClosed) {
        emit(state.copyWith(
          personaUsername: result.username,
          personaDescription: result.personaDescription,
          profileImageData: result.profileImageData,
          profileImageMimeType: result.profileImageMimeType,
          isPersonaLoading: false,
          isPersonaReady: true,
        ));
      }
    }).catchError((e) {
      if (!isClosed) {
        // Use fallback values on error
        final fallbackUsername = 'agent_${topic.split(' ').first.toLowerCase()}';
        emit(state.copyWith(
          personaUsername: fallbackUsername,
          personaDescription: 'Your personal guide for $topic.',
          isPersonaLoading: false,
          isPersonaReady: true,
        ));
      }
    });
  }

  // NEW: Regenerate profile image
  Future<void> regenerateProfileImage() async {
    if (state.isRegeneratingImage) return;
    
    emit(state.copyWith(isRegeneratingImage: true));
    
    try {
      final newImage = await _personaService.regenerateProfileImage(
        state.topic,
        state.personaDescription ?? '',
      );
      
      if (!isClosed) {
        emit(state.copyWith(
          profileImageData: newImage,
          isRegeneratingImage: false,
        ));
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(isRegeneratingImage: false));
      }
    }
  }

  // NEW: Editable persona methods
  void updatePersonaUsername(String value) => emit(state.copyWith(personaUsername: value));
  void updatePersonaDescription(String value) => emit(state.copyWith(personaDescription: value));

  // ... existing toggle/add/next methods ...

  /// Create and save the agent to repository
  Future<AgentModel?> createAgent() async {
    emit(state.copyWith(status: CubitStatus.loading));

    try {
      final agentId = const Uuid().v4();

      // Use personaUsername if available, otherwise fall back to agentName
      final displayName = state.personaUsername?.isNotEmpty == true 
          ? state.personaUsername! 
          : state.agentName;

      final agent = AgentModel(
        id: agentId,
        title: state.agentTitle,
        agentName: displayName, // Use persona username
        summary: AISummaryModel(
          summary: state.personaDescription ?? 'An AI agent that helps with ${state.topic}',
          important: 'Created based on your preferences: ${getAllPreferences().join(", ")}',
        ),
        preferredContent: getAllPreferences(),
        // NEW: Store profile image data if available
        profileImageData: state.profileImageData,
        profileImageMimeType: state.profileImageMimeType,
      );

      final repository = gi<AgentRepository>();
      await repository.create(agent);

      final generationService = gi<PractaeGenerationService>();
      await generationService.ensureAgentHasUpcomingPractae(agent.id);

      emit(state.copyWith(status: CubitStatus.success));
      return agent;
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error, errorMessage: e.toString()));
      return null;
    }
  }

  @override
  Future<void> close() {
    _responseSubscription?.cancel();
    _service.dispose();
    _personaService.dispose(); // NEW: dispose persona service
    return super.close();
  }
}
```

### 5. Create: `lib/features/agent/screens/agent_persona_screen.dart`

Replace the current ready screen with the new persona screen.

```dart
class AgentPersonaScreen extends StatefulWidget {
  const AgentPersonaScreen({super.key});

  @override
  State<AgentPersonaScreen> createState() => _AgentPersonaScreenState();
}

class _AgentPersonaScreenState extends State<AgentPersonaScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final state = context.read<AgentCreationCubit>().state;
    _nameController = TextEditingController(text: state.personaUsername ?? '');
    _descriptionController = TextEditingController(text: state.personaDescription ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createAgent(BuildContext context) async {
    final cubit = context.read<AgentCreationCubit>();
    // Update with final edited values
    cubit.updatePersonaUsername(_nameController.text);
    cubit.updatePersonaDescription(_descriptionController.text);
    
    final agent = await cubit.createAgent();
    if (agent != null && context.mounted) {
      Navigator.of(context).pop(agent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentCreationCubit, AgentCreationState>(
      builder: (context, state) {
        if (state.status == CubitStatus.loading) {
          return const AgentCreationLoadingState(message: 'Creating your agent...');
        }

        // If persona still loading, show loading for persona section
        final isPersonaReady = state.isPersonaReady;

        return Scaffold(
          backgroundColor: agentCreationBackgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                // Header with logo
                _Header(onClose: () => Navigator.of(context).maybePop()),
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 27),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        const _TitleBox(text: 'Create your agent'),
                        const SizedBox(height: 32),
                        
                        // Profile Picture (AI-generated image, can regenerate)
                        _ProfilePictureSection(
                          imageData: state.profileImageData,
                          isLoading: !isPersonaReady,
                          isRegenerating: state.isRegeneratingImage,
                          onRegenerate: () => context.read<AgentCreationCubit>().regenerateProfileImage(),
                        ),
                        const SizedBox(height: 16),
                        
                        // Name (editable)
                        _EditableNameField(
                          controller: _nameController,
                          isLoading: !isPersonaReady,
                        ),
                        const SizedBox(height: 24),
                        
                        // Persona Description (editable)
                        _EditableDescriptionBox(
                          controller: _descriptionController,
                          isLoading: !isPersonaReady,
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
                
                // Create button
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: AgentCreationNextButton(
                    onTap: isPersonaReady ? () => _createAgent(context) : () {},
                    label: 'Create',
                    icon: Icons.check,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Private widgets

class _Header extends StatelessWidget {
  const _Header({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(AppImages.practaeLogo, height: 24), // or similar logo
        ],
      ),
    );
  }
}

class _TitleBox extends StatelessWidget {
  const _TitleBox({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        text,
        style: AppFonts.bodyMedium(color: AppColors.text),
      ),
    );
  }
}

/// Profile picture section displaying AI-generated image
class _ProfilePictureSection extends StatelessWidget {
  const _ProfilePictureSection({
    required this.imageData,
    required this.isLoading,
    required this.isRegenerating,
    required this.onRegenerate,
  });
  
  final Uint8List? imageData;
  final bool isLoading;
  final bool isRegenerating;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    // Show loading placeholder while generating
    if (isLoading) {
      return Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: CircularProgressIndicator(color: AppColors.purple)),
      );
    }

    return Column(
      children: [
        // Profile image container
        Stack(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: imageData != null
                  ? Image.memory(
                      imageData!,
                      fit: BoxFit.cover,
                      width: 100,
                      height: 100,
                    )
                  : const Icon(Icons.person, size: 48, color: Colors.grey),
            ),
            
            // Regenerating overlay
            if (isRegenerating)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Regenerate button
        GestureDetector(
          onTap: isRegenerating ? null : onRegenerate,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.refresh,
                  size: 14,
                  color: isRegenerating ? Colors.grey : AppColors.purple,
                ),
                const SizedBox(width: 4),
                Text(
                  'Regenerate',
                  style: AppFonts.caption(
                    color: isRegenerating ? Colors.grey : AppColors.purple,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EditableNameField extends StatelessWidget {
  const _EditableNameField({required this.controller, required this.isLoading});
  
  final TextEditingController controller;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        width: 120,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(24),
      ),
      child: IntrinsicWidth(
        child: TextField(
          controller: controller,
          textAlign: TextAlign.center,
          decoration: const InputDecoration(
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
          style: AppFonts.bodyMedium(color: AppColors.text),
        ),
      ),
    );
  }
}

class _EditableDescriptionBox extends StatelessWidget {
  const _EditableDescriptionBox({required this.controller, required this.isLoading});
  
  final TextEditingController controller;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: 5,
        minLines: 3,
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: 'Describe your agent persona...',
        ),
        style: AppFonts.bodyMedium(color: AppColors.text),
      ),
    );
  }
}
```

### 6. Modify: `lib/features/agent/screens/agent_creation_flow.dart`

Update to use `AgentPersonaScreen` instead of `AgentReadyScreen`.

```dart
import 'package:practae/features/agent/screens/agent_persona_screen.dart';
// Remove: import 'package:practae/features/agent/screens/agent_ready_screen.dart';

// In _AgentCreationFlowContent build method:
if (state.currentStep > state.questions.length) {
  return const AgentPersonaScreen(); // Changed from AgentReadyScreen
}
```

### 7. Delete: `lib/features/agent/screens/agent_ready_screen.dart`

This file is replaced by `agent_persona_screen.dart`.

## UI Design (Based on Attached Image)

```
┌─────────────────────────────────┐
│           [Logo]                │
│                                 │
│    ┌───────────────────────┐    │
│    │  Create your agent    │    │
│    └───────────────────────┘    │
│                                 │
│         ┌─────────┐             │
│         │  [AI    │             │
│         │  IMAGE] │ ← AI-generated
│         │         │             │
│         └─────────┘             │
│       [Regenerate] ← Tap to     │
│                      regenerate │
│                                 │
│      ┌──────────────┐           │
│      │    Name      │ ← Editable│
│      └──────────────┘           │
│                                 │
│    ┌────────────────────────┐   │
│    │                        │   │
│    │  A focused young       │   │
│    │  professional who's a  │   │
│    │  few steps ahead of    │← Editable
│    │  you—practical...      │   │
│    │                        │   │
│    └────────────────────────┘   │
│                                 │
│                                 │
│        ┌──────────────┐         │
│        │   Create     │         │
│        └──────────────┘         │
│                                 │
└─────────────────────────────────┘
```

## Expected Behavior

1. User enters topic on AgentStartScreen and taps Next
2. AgentCreationService is called (awaited) - generates questions, name, title
3. AgentPersonaService is called (NOT awaited) - generates persona + profile image in background
4. User goes through AgentOptionsScreen(s) answering questions
5. User arrives at AgentPersonaScreen:
   - If persona is ready: Show AI-generated profile image, username, description
   - If persona still loading: Show loading placeholders
6. User can:
   - Tap "Regenerate" to get a new AI-generated profile image
   - Edit username (inline text field)
   - Edit persona description (text area)
7. User taps "Create" → agent is created with edited values and profile image

## Edge Cases

- Persona generation fails → Use fallback/default values (no image)
- Image generation fails → Show placeholder icon, allow regeneration
- User finishes questions before persona ready → Show loading state on persona screen
- User quickly taps through → Persona should still load in background
- Regenerate fails → Keep existing image, show error toast

## Additional Model Updates

### Modify: `lib/shared/domain/models/agent_model.dart`

Add profile image fields to store the AI-generated image:

```dart
import 'dart:typed_data';

class AgentModel with EquatableMixin {
  final String id;
  final String title;
  final String agentName;
  final AISummaryModel summary;
  final List<String> preferredContent;
  final List<PersonalizeDataModel>? personalization;
  final bool isRetired;
  
  // NEW: Profile image fields
  final Uint8List? profileImageData;      // AI-generated profile image bytes
  final String? profileImageMimeType;     // Image MIME type (e.g., 'image/png')
  final String? profileImageUrl;          // Fallback Unsplash URL for profile image

  const AgentModel({
    required this.id,
    required this.title,
    required this.agentName,
    required this.summary,
    required this.preferredContent,
    this.personalization,
    this.isRetired = false,
    // NEW
    this.profileImageData,
    this.profileImageMimeType,
    this.profileImageUrl,
  });

  AgentModel copyWith({
    // ... existing params ...
    Uint8List? profileImageData,
    String? profileImageMimeType,
    String? profileImageUrl,
  }) {
    return AgentModel(
      // ... existing assignments ...
      profileImageData: profileImageData ?? this.profileImageData,
      profileImageMimeType: profileImageMimeType ?? this.profileImageMimeType,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  @override
  List<Object?> get props => [
    // ... existing props ...
    profileImageData,
    profileImageMimeType,
    profileImageUrl,
  ];
}
```

**Note**: The AgentRepository and any Firebase/storage code may also need updates to persist the image. For now, the image is stored in-memory and passed through the model.

---

## NEW SECTION: Profile Image Usage in Screens

### Modify: `lib/shared/ai/models/agent_persona_response.dart`

Add fallback Unsplash URL field:

```dart
import 'dart:typed_data';

/// Result of persona generation including profile image
class AgentPersonaResult {
  final String username;
  final String personaDescription;
  final Uint8List? profileImageData;
  final String? profileImageMimeType;
  final String? fallbackImageUrl;  // NEW: Unsplash fallback URL

  const AgentPersonaResult({
    required this.username,
    required this.personaDescription,
    this.profileImageData,
    this.profileImageMimeType,
    this.fallbackImageUrl,  // NEW
  });

  bool get hasImage => profileImageData != null && profileImageData!.isNotEmpty;
  bool get hasFallbackUrl => fallbackImageUrl != null && fallbackImageUrl!.isNotEmpty;  // NEW
}
```

### Modify: `lib/shared/ai/services/agent_persona_service.dart`

Update prompt to include Unsplash URL:

```dart
final prompt = '''
Generate a persona for an AI agent about: $topic

Provide:
1. USERNAME: A catchy social media style username (like Twitter usernames)
2. PERSONA: A 2-3 sentence description of who this agent is
3. UNSPLASH_URL: A relevant Unsplash image URL for fallback profile (format: https://images.unsplash.com/photo-XXXXX?w=400)
4. IMAGE: Generate a profile picture for this agent

Format your text response as:
USERNAME: [username here]
PERSONA: [description here]
UNSPLASH_URL: [unsplash url here]

Then generate a matching profile image.
''';

// Update _parseTextResponse to extract UNSPLASH_URL:
_ParsedPersona _parseTextResponse(String text) {
  // ... existing username/persona parsing ...
  
  final unsplashMatch = RegExp(r'UNSPLASH_URL:\s*(https://images\.unsplash\.com/[^\s\n]+)', caseSensitive: false).firstMatch(text);
  String? fallbackUrl;
  if (unsplashMatch != null) {
    fallbackUrl = unsplashMatch.group(1)?.trim();
  }
  
  return _ParsedPersona(
    username: username,
    personaDescription: personaDescription,
    fallbackImageUrl: fallbackUrl,  // NEW
  );
}
```

### Modify: `lib/features/agent/logic/agent_creation_cubit.dart`

Add fallback URL to state:

```dart
class AgentCreationState extends Equatable {
  // ... existing fields ...
  
  final String? profileImageUrl;  // NEW: Fallback Unsplash URL
  
  // ... copyWith update ...
}

// In _triggerPersonaGeneration:
emit(state.copyWith(
  personaUsername: result.username,
  personaDescription: result.personaDescription,
  profileImageData: result.profileImageData,
  profileImageMimeType: result.profileImageMimeType,
  profileImageUrl: result.fallbackImageUrl,  // NEW
  isPersonaLoading: false,
  isPersonaReady: true,
));
```

### Modify: `lib/features/home/widgets/agent_card.dart`

Update to accept and display profile image:

```dart
import 'dart:typed_data';

class AgentCard extends StatelessWidget {
  const AgentCard({
    required this.name,
    required this.description,
    required this.onTap,
    this.profileImageData,    // NEW
    this.profileImageUrl,     // NEW
    super.key,
  });

  final String name;
  final String description;
  final VoidCallback onTap;
  final Uint8List? profileImageData;   // NEW
  final String? profileImageUrl;       // NEW

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // ... existing code ...
      child: Row(
        children: [
          // Replace placeholder with actual image
          _AgentProfileImage(
            imageData: profileImageData,
            fallbackUrl: profileImageUrl,
            agentName: name,
          ),
          // ... rest of card ...
        ],
      ),
    );
  }
}

class _AgentProfileImage extends StatelessWidget {
  const _AgentProfileImage({
    required this.agentName,
    this.imageData,
    this.fallbackUrl,
  });
  
  final String agentName;
  final Uint8List? imageData;
  final String? fallbackUrl;

  @override
  Widget build(BuildContext context) {
    // Priority: 1) AI-generated image, 2) Unsplash URL, 3) Pravatar fallback
    ImageProvider imageProvider;
    
    if (imageData != null && imageData!.isNotEmpty) {
      imageProvider = MemoryImage(imageData!);
    } else if (fallbackUrl != null && fallbackUrl!.isNotEmpty) {
      imageProvider = NetworkImage(fallbackUrl!);
    } else {
      // Last resort: pravatar based on name
      final seed = agentName.hashCode.abs() % 1000;
      imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
        image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
      ),
    );
  }
}
```

### Modify: `lib/features/home/screens/agents_screen.dart`

Pass profile image to AgentCard:

```dart
AgentCard(
  name: agents[index].agentName.removeAll('@'),
  description: agents[index].summary.summary,
  profileImageData: agents[index].profileImageData,   // NEW
  profileImageUrl: agents[index].profileImageUrl,     // NEW
  onTap: () => context.push(AppRoute.agentDetail.route(id: agents[index].id)),
),
```

### Modify: `lib/features/home/widgets/post_card.dart`

Update `_AgentAvatar` to accept optional profile image:

```dart
class _AgentAvatar extends StatelessWidget {
  final String agentName;
  final Uint8List? profileImageData;  // NEW
  final String? profileImageUrl;      // NEW

  const _AgentAvatar({
    required this.agentName,
    this.profileImageData,   // NEW
    this.profileImageUrl,    // NEW
  });

  @override
  Widget build(BuildContext context) {
    // Priority: 1) AI-generated image, 2) Unsplash URL, 3) Pravatar fallback
    ImageProvider imageProvider;
    
    if (profileImageData != null && profileImageData!.isNotEmpty) {
      imageProvider = MemoryImage(profileImageData!);
    } else if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(profileImageUrl!);
    } else {
      // Fallback to pravatar
      final seed = agentName.hashCode.abs() % 1000;
      imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
    }

    return Container(
      width: 37,
      height: 37,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
        image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
        boxShadow: [BoxShadow(offset: Offset(0, 5), blurRadius: 1, color: black015)],
      ),
    );
  }
}
```

### Modify: `lib/features/home/widgets/post_card.dart`

Update `PostCard` to accept optional profile image parameters:

```dart
class PostCard extends StatelessWidget {
  final PostModel post;
  final String? content;
  final int? contentIndex;
  final bool threadView;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onBookmark;
  
  // NEW: Agent profile image from lookup
  final Uint8List? agentProfileImageData;
  final String? agentProfileImageUrl;

  const PostCard({
    required this.post,
    // ... existing params ...
    this.agentProfileImageData,  // NEW
    this.agentProfileImageUrl,   // NEW
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return /* ... existing code ... */
      Row(
        children: [
          _AgentAvatar(
            agentName: post.agentName,
            profileImageData: agentProfileImageData,   // NEW
            profileImageUrl: agentProfileImageUrl,     // NEW
          ),
          // ... rest of row ...
        ],
      ),
    // ...
  }
}
```

### Modify: `lib/features/home/screens/feeds_screen.dart`

Look up agent profile image from AgentBloc when building PostCard:

```dart
// In _FeedList build method, within the itemBuilder:
itemBuilder: (context, index) {
  final post = posts[index];
  
  // Look up agent profile from AgentBloc
  final agentState = context.read<AgentBloc>().state;
  final agent = agentState.agents.where((a) => a.id == post.agentId).firstOrNull;

  return PostCard(
    post: post,
    agentProfileImageData: agent?.profileImageData,   // NEW
    agentProfileImageUrl: agent?.profileImageUrl,     // NEW
    onTap: () => ...,
    // ... other callbacks ...
  );
}
```

### Update: `assets/prompts/agent_persona_system.txt`

```text
You are a creative persona designer for AI agents. When given a topic, you create:

1. A catchy social media style username (like Twitter usernames - creative, memorable, without @ symbol)
2. A 2-3 sentence persona description that describes WHO this agent is - their personality, approach, and the value they provide
3. A fallback Unsplash image URL that matches the topic (always use format: https://images.unsplash.com/photo-XXXXX?w=400)
4. A profile picture that visually represents this agent

Persona examples:
- "A focused young professional who's a few steps ahead of you—practical, relatable, and straight to the point. They've been where you are, made the mistakes, and now help you learn faster with real-world insights and bite-sized lessons."
- "Your no-nonsense mentor who cuts through the noise. They break down complex topics into actionable steps, mixing humor with hard-earned wisdom."

Unsplash URL examples by topic:
- Technology/Programming: https://images.unsplash.com/photo-1531297484001-80022131f5a1?w=400
- Fitness/Health: https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400
- Finance/Investing: https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=400
- Art/Creative: https://images.unsplash.com/photo-1541701494587-cb58502866ab?w=400
- Science/Research: https://images.unsplash.com/photo-1507413245164-6160d8298b31?w=400
- Business/Leadership: https://images.unsplash.com/photo-1560179707-f14e90ef3623?w=400
- Education/Learning: https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=400
- Music/Entertainment: https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400
- Food/Cooking: https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=400
- Travel/Adventure: https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=400

For the profile image, create something that matches the persona:
- For professional topics: A friendly, approachable person or professional setting
- For creative topics: An artistic, colorful character or abstract design
- For technical topics: A modern, clean design with tech elements
- For lifestyle topics: A relatable, lifestyle-focused image

Always respond with USERNAME:, PERSONA:, and UNSPLASH_URL: labels, then generate the image.
```

---

## Files Summary

| Action | File |
|--------|------|
| Modify | `lib/shared/ai/models/agent_persona_response.dart` - Add `fallbackImageUrl` field |
| Modify | `lib/shared/ai/services/agent_persona_service.dart` - Parse UNSPLASH_URL from AI response |
| Modify | `assets/prompts/agent_persona_system.txt` - Add UNSPLASH_URL instruction |
| Modify | `lib/features/agent/logic/agent_creation_cubit.dart` - Add `profileImageUrl` to state |
| Modify | `lib/shared/domain/models/agent_model.dart` - Add `profileImageUrl` field |
| Modify | `lib/features/home/widgets/agent_card.dart` - Accept and display profile image |
| Modify | `lib/features/home/screens/agents_screen.dart` - Pass profile image to AgentCard |
| Modify | `lib/features/home/widgets/post_card.dart` - Update PostCard and _AgentAvatar to use profile image |
| Modify | `lib/features/home/screens/feeds_screen.dart` - Look up agent profile and pass to PostCard |

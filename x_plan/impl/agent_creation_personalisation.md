# Agent Creation Personalisation Flow

## Overview
Replace the chat-based agent creation with a multi-step personalisation flow. Users go through guided screens to define their agent's topic and preferences, with AI generating options at each step.

## Flow
1. **Start Screen** - User enters what topic/area the agent should tweet about
2. **Loading State** - Call AI to get agent name/title and first set of options
3. **Options Screen(s)** - User selects from AI-generated options (multi-select with checkbox)
4. **Agent Ready Screen** - Show success state with "Create" button

## Files to Create/Modify

### 1. Create: `lib/features/agent/screens/agent_creation_flow.dart`
Main flow coordinator screen

### 2. Create: `lib/features/agent/screens/agent_start_screen.dart`
Initial topic input screen (similar to demo_start_personalisation.dart)

### 3. Create: `lib/features/agent/screens/agent_options_screen.dart`
Options selection screen (similar to demo_options_personalisation.dart)

### 4. Create: `lib/features/agent/screens/agent_ready_screen.dart`
Success screen with create button

### 5. Create: `lib/features/agent/logic/agent_creation_cubit.dart`
State management for the creation flow

### 6. Create: `lib/features/agent/services/agent_creation_service.dart`
Service extending GeminiService for AI calls

---

## Pseudo Code

### 1. `lib/features/agent/services/agent_creation_service.dart`

```dart
import 'package:practae/shared/ai/gemini_service.dart';

class AgentCreationService extends GeminiService {
  // Generate agent name, title, and initial options from topic
  Future<AgentCreationResponse> generateAgentFromTopic(String topic) async {
    // Call Gemini with prompt to generate:
    // - Agent name
    // - Agent title/description
    // - List of focus options for user to select
    ...
  }

  // Generate next set of options based on selections
  Future<List<String>> generateNextOptions({
    required String topic,
    required List<String> previousSelections,
    required int questionIndex,
  }) async {
    // Call Gemini to generate contextual options
    ...
  }
}

class AgentCreationResponse {
  final String agentName;
  final String agentTitle;
  final String questionText;
  final List<String> options;
  ...
}
```

### 2. `lib/features/agent/logic/agent_creation_cubit.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/enums/cubit_status.dart';

class AgentCreationState {
  final CubitStatus status;
  final int currentStep; // 0: start, 1: options1, 2: options2, 3: ready
  final String topic;
  final String agentName;
  final String agentTitle;
  final String currentQuestionText;
  final List<String> currentOptions;
  final Set<int> selectedOptions;
  final List<List<String>> allSelections; // Store selections from each step
  ...
}

class AgentCreationCubit extends Cubit<AgentCreationState> {
  final AgentCreationService _service;

  AgentCreationCubit(this._service) : super(AgentCreationState.initial());

  // Submit topic and get AI response
  Future<void> submitTopic(String topic) async {
    emit(state.copyWith(status: CubitStatus.loading, topic: topic));
    try {
      final response = await _service.generateAgentFromTopic(topic);
      emit(state.copyWith(
        status: CubitStatus.success,
        currentStep: 1,
        agentName: response.agentName,
        agentTitle: response.agentTitle,
        currentQuestionText: response.questionText,
        currentOptions: response.options,
      ));
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error));
    }
  }

  void toggleOption(int index) { ... }

  Future<void> nextStep() async {
    // Save current selections
    // If more questions, fetch next options from AI
    // If done, move to ready state
    ...
  }

  Future<void> createAgent() async {
    // Call draft agent service to create the agent
    ...
  }
}
```

### 3. `lib/features/agent/screens/agent_start_screen.dart`

```dart
class AgentStartScreen extends StatelessWidget {
  // Similar structure to demo_start_personalisation.dart
  // - Header with progress bar + close button
  // - Geometric icons (circle, triangle, square)
  // - Title: "What should your agent tweet about?"
  // - User response pills (right aligned)
  // - Suggestions at bottom (hidden after first response)
  // - Bottom input field
  // - Animated Next button (appears after response)

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentCreationCubit, AgentCreationState>(
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _Header(progress: 0.25, onClose: ...),
                Expanded(
                  child: Column(
                    children: [
                      // Icons row
                      // Title
                      // User responses as pills
                      const Spacer(),
                      // Suggestions (if no responses yet)
                    ],
                  ),
                ),
                _BottomInput(onSend: (text) => cubit.submitTopic(text)),
                // Animated Next button
              ],
            ),
          ),
        );
      },
    );
  }
}
```

### 4. `lib/features/agent/screens/agent_options_screen.dart`

```dart
class AgentOptionsScreen extends StatelessWidget {
  // Similar structure to demo_options_personalisation.dart
  // - Header with progress bar + close button
  // - Geometric icons
  // - Question text from AI
  // - Multi-select options with rounded checkbox
  // - Bottom input to add custom option
  // - Animated Next button (appears when option selected)

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentCreationCubit, AgentCreationState>(
      builder: (context, state) {
        // Show loading if fetching options
        if (state.status == CubitStatus.loading) {
          return _LoadingState();
        }

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _Header(progress: state.currentStep * 0.25, onClose: ...),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Icons row
                        // Question text
                        // Options with checkboxes
                      ],
                    ),
                  ),
                ),
                _BottomInput(onSend: (text) => cubit.addCustomOption(text)),
                // Animated Next button
              ],
            ),
          ),
        );
      },
    );
  }
}
```

### 5. `lib/features/agent/screens/agent_ready_screen.dart`

```dart
class AgentReadyScreen extends StatelessWidget {
  // Success screen showing:
  // - Agent avatar/icon
  // - "Your agent is ready!" text
  // - Agent name and title
  // - Create button

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentCreationCubit, AgentCreationState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Success icon/animation
                // "Your agent is ready!"
                // Agent name: state.agentName
                // Agent title: state.agentTitle
                const Spacer(),
                // Create button (full width, dark)
              ],
            ),
          ),
        );
      },
    );
  }
}
```

### 6. `lib/features/agent/screens/agent_creation_flow.dart`

```dart
class AgentCreationFlow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AgentCreationCubit(AgentCreationService()),
      child: BlocBuilder<AgentCreationCubit, AgentCreationState>(
        builder: (context, state) {
          // Route based on currentStep
          switch (state.currentStep) {
            case 0:
              return const AgentStartScreen();
            case 1:
            case 2:
              return const AgentOptionsScreen();
            case 3:
              return const AgentReadyScreen();
            default:
              return const AgentStartScreen();
          }
        },
      ),
    );
  }
}
```

---

## Navigation Integration

Update the "Create Agent" button to navigate to `AgentCreationFlow` instead of the chat-based flow.

---

## Expected Behavior

1. User taps "Create Agent" → Shows AgentStartScreen
2. User types topic (e.g., "Finance tips") → Pill appears on right
3. User taps "Next" → Loading state → AI generates agent name/title + options
4. Shows AgentOptionsScreen with AI-generated options
5. User selects options → Taps "Next" → Loading → Next options (or ready screen)
6. After all questions → AgentReadyScreen with agent details
7. User taps "Create" → Agent is created → Navigate back/to agent detail

## Edge Cases

- Handle AI service errors with retry option
- Empty topic validation
- Minimum 1 option must be selected to proceed
- Back navigation should go to previous step
- Close should confirm exit if in progress

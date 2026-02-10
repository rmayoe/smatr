import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/shared/ai/models/agent_creation_response.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/ai/services/agent_creation_service.dart';
import 'package:practae/shared/ai/services/agent_persona_service.dart';
import 'package:practae/shared/ai/services/suggested_topics_service.dart';
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/suggested_question_model.dart';
import 'package:practae/shared/domain/models/suggested_topic_model.dart';
import 'package:uuid/uuid.dart';

class AgentCreationState extends Equatable {
  final CubitStatus status;
  final int currentStep; // 0: start, 1+: question screens, final: ready/persona
  final String topic;
  final String agentName;
  final String agentTitle;
  final List<AgentQuestion> questions; // All questions loaded upfront
  final int currentQuestionIndex;
  final List<String> currentOptions; // Current question's options (can be modified with custom)
  final Set<int> selectedOptions;
  final List<List<String>> allSelections; // All answers per question
  final String? errorMessage;

  // Persona trait fields
  final String personaUsername;
  final String personaDescription;
  final Uint8List? profileImageData;
  final String? profileImageMimeType;
  final String? profileImageUrl; // Fallback Unsplash URL
  final bool isPersonaLoading;
  final bool isPersonaReady;
  final bool isRegeneratingImage;

  // Suggested topics fields
  final List<SuggestedTopicModel>? suggestedTopics;
  final SuggestedQuestionModel? currentQuestion;
  final bool isSuggestedTopicsLoading;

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
    // Persona defaults
    this.personaUsername = '',
    this.personaDescription = '',
    this.profileImageData,
    this.profileImageMimeType,
    this.profileImageUrl,
    this.isPersonaLoading = false,
    this.isPersonaReady = false,
    this.isRegeneratingImage = false,
    // Suggested topics defaults
    this.suggestedTopics,
    this.currentQuestion,
    this.isSuggestedTopicsLoading = false,
  });

  /// Get current question text
  String get currentQuestionText {
    if (questions.isEmpty || currentQuestionIndex >= questions.length) return '';
    return questions[currentQuestionIndex].questionText;
  }

  /// Get total number of questions
  int get totalQuestions => questions.length;

  /// Check if current question allows multi-select
  bool get isCurrentMultiSelect {
    if (questions.isEmpty || currentQuestionIndex >= questions.length) return true;
    return questions[currentQuestionIndex].isMultiSelect;
  }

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
    // Persona fields
    String? personaUsername,
    String? personaDescription,
    Uint8List? profileImageData,
    String? profileImageMimeType,
    String? profileImageUrl,
    bool? isPersonaLoading,
    bool? isPersonaReady,
    bool? isRegeneratingImage,
    bool clearProfileImage = false,
    // Suggested topics fields
    List<SuggestedTopicModel>? suggestedTopics,
    SuggestedQuestionModel? currentQuestion,
    bool? isSuggestedTopicsLoading,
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
      personaUsername: personaUsername ?? this.personaUsername,
      personaDescription: personaDescription ?? this.personaDescription,
      profileImageData: clearProfileImage ? null : (profileImageData ?? this.profileImageData),
      profileImageMimeType: clearProfileImage
          ? null
          : (profileImageMimeType ?? this.profileImageMimeType),
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      isPersonaLoading: isPersonaLoading ?? this.isPersonaLoading,
      isPersonaReady: isPersonaReady ?? this.isPersonaReady,
      isRegeneratingImage: isRegeneratingImage ?? this.isRegeneratingImage,
      suggestedTopics: suggestedTopics ?? this.suggestedTopics,
      currentQuestion: currentQuestion ?? this.currentQuestion,
      isSuggestedTopicsLoading: isSuggestedTopicsLoading ?? this.isSuggestedTopicsLoading,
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
    personaUsername,
    personaDescription,
    profileImageData,
    profileImageMimeType,
    profileImageUrl,
    isPersonaLoading,
    isPersonaReady,
    isRegeneratingImage,
    suggestedTopics,
    currentQuestion,
    isSuggestedTopicsLoading,
  ];
}

class AgentCreationCubit extends Cubit<AgentCreationState> {
  final AgentCreationService _service;
  final AgentPersonaService _personaService;
  final SuggestedTopicsService _suggestedTopicsService;
  StreamSubscription<GeminiResponse>? _responseSubscription;

  AgentCreationCubit(this._service, this._personaService, this._suggestedTopicsService)
    : super(const AgentCreationState());

  Future<void> initialize() async {
    await _service.init();
    await _personaService.init();
    await _suggestedTopicsService.init();
    _responseSubscription = _service.responseStream.listen(
      _handleResponse,
      onError: (error) {
        if (error is GeminiError) {
          emit(state.copyWith(status: CubitStatus.error, errorMessage: error.message));
        }
      },
    );
  }

  void _handleResponse(GeminiResponse response) {
    // Look for generate_agent function call
    final generateAgentCall = response.functionCalls
        .where((call) => call.name == 'generate_agent')
        .firstOrNull;

    if (generateAgentCall != null) {
      final args = generateAgentCall.args;
      final creationResponse = AgentCreationResponse.fromJson(args);

      // Get first question's options
      final firstQuestionOptions = creationResponse.questions.isNotEmpty
          ? creationResponse.questions[0].options
          : <String>[];

      emit(
        state.copyWith(
          status: CubitStatus.success,
          currentStep: 1,
          agentName: creationResponse.agentName,
          agentTitle: creationResponse.agentTitle,
          questions: creationResponse.questions,
          currentQuestionIndex: 0,
          currentOptions: firstQuestionOptions,
          selectedOptions: {},
        ),
      );
    }
  }

  /// Submit topic and get AI response with agent details and ALL questions
  Future<void> submitTopic(String topic) async {
    emit(state.copyWith(status: CubitStatus.loading, topic: topic));
    await _service.generateAgentFromTopic(topic);
  }

  /// Toggle option selection
  void toggleOption(int index) {
    final newSelected = Set<int>.from(state.selectedOptions);
    if (newSelected.contains(index)) {
      newSelected.remove(index);
    } else {
      newSelected.add(index);
    }
    emit(state.copyWith(selectedOptions: newSelected));
  }

  /// Add custom option from text input
  void addCustomOption(String text) {
    if (text.trim().isEmpty) return;
    final newOptions = List<String>.from(state.currentOptions)..add(text.trim());
    final newSelected = Set<int>.from(state.selectedOptions)..add(newOptions.length - 1);
    emit(state.copyWith(currentOptions: newOptions, selectedOptions: newSelected));
  }

  /// Move to next question (no AI call - questions are preloaded)
  void nextStep() {
    // Save current selections
    final currentSelectionTexts = state.selectedOptions
        .map((index) => state.currentOptions[index])
        .toList();

    final newAllSelections = List<List<String>>.from(state.allSelections)
      ..add(currentSelectionTexts);

    final nextQuestionIndex = state.currentQuestionIndex + 1;

    // Check if we've answered all questions -> go to persona/ready screen
    if (nextQuestionIndex >= state.questions.length) {
      emit(
        state.copyWith(
          currentStep: state.questions.length + 1, // Persona/Ready step
          allSelections: newAllSelections,
          status: CubitStatus.success,
          isPersonaLoading: true,
        ),
      );
      // Trigger persona generation in the background (fire-and-forget)
      _triggerPersonaGeneration();
      return;
    }

    // Move to next question (no AI call needed)
    final nextQuestion = state.questions[nextQuestionIndex];
    emit(
      state.copyWith(
        status: CubitStatus.success,
        currentStep: state.currentStep + 1,
        currentQuestionIndex: nextQuestionIndex,
        currentOptions: nextQuestion.options,
        selectedOptions: {},
        allSelections: newAllSelections,
      ),
    );
  }

  /// Background persona generation (fire-and-forget)
  Future<void> _triggerPersonaGeneration() async {
    try {
      final result = await _personaService.generatePersona(state.topic);

      if (isClosed) return;

      emit(
        state.copyWith(
          personaUsername: result.username,
          personaDescription: result.personaDescription,
          profileImageData: result.profileImageData,
          profileImageMimeType: result.profileImageMimeType,
          profileImageUrl: result.fallbackImageUrl,
          isPersonaLoading: false,
          isPersonaReady: true,
        ),
      );
    } catch (e) {
      if (isClosed) return;

      // On error, fall back to agent name and empty description
      emit(
        state.copyWith(
          personaUsername: state.agentName,
          personaDescription: 'Your AI assistant for ${state.topic}',
          isPersonaLoading: false,
          isPersonaReady: true,
        ),
      );
    }
  }

  /// Generate suggested topics (awaited during agent creation)
  Future<void> _generateSuggestedTopics() async {
    try {
      final result = await _suggestedTopicsService.generateTopics(getAllPreferences(), state.topic);

      if (isClosed) return;

      // Set currentQuestion to first question of first topic
      SuggestedQuestionModel? firstQuestion;
      if (result.topics.isNotEmpty && result.topics[0].questions.isNotEmpty) {
        firstQuestion = result.topics[0].questions[0];
      }

      emit(
        state.copyWith(
          suggestedTopics: result.topics,
          currentQuestion: firstQuestion,
          isSuggestedTopicsLoading: false,
        ),
      );
    } catch (e) {
      if (isClosed) return;

      // On error, just mark as done (suggested topics are optional)
      emit(state.copyWith(isSuggestedTopicsLoading: false));
    }
  }

  /// Regenerate just the profile image
  Future<void> regenerateProfileImage() async {
    emit(state.copyWith(isRegeneratingImage: true));

    try {
      final result = await _personaService.regenerateProfileImage(
        state.topic,
        state.personaDescription,
      );

      if (isClosed) return;

      if (result != null) {
        emit(
          state.copyWith(
            profileImageData: result,
            profileImageMimeType: 'image/png',
            isRegeneratingImage: false,
          ),
        );
      } else {
        emit(state.copyWith(isRegeneratingImage: false));
      }
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isRegeneratingImage: false));
    }
  }

  /// Update persona username (editable)
  void updatePersonaUsername(String username) {
    emit(state.copyWith(personaUsername: username));
  }

  /// Update persona description (editable)
  void updatePersonaDescription(String description) {
    emit(state.copyWith(personaDescription: description));
  }

  /// Check if we're on the last question
  bool get isLastQuestion => state.currentQuestionIndex >= state.questions.length - 1;

  /// Check if we should show ready screen
  bool get isReadyStep => state.currentStep > state.questions.length;

  /// Get all selected preferences as flat list
  List<String> getAllPreferences() {
    return state.allSelections.expand((list) => list).toList();
  }

  /// Save image bytes to app documents directory
  Future<String?> _saveImageToFile(Uint8List imageData) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'agent_${const Uuid().v4()}.png';
      final file = File('${directory.path}/images/$fileName');

      // Create images directory if it doesn't exist
      await file.parent.create(recursive: true);

      // Write image data to file
      await file.writeAsBytes(imageData);

      return file.path;
    } catch (e) {
      return null;
    }
  }

  /// Create and save the agent to repository (similar to create_agent_function)
  Future<AgentModel?> createAgent() async {
    emit(state.copyWith(status: CubitStatus.loading, isSuggestedTopicsLoading: true));

    try {
      // Generate suggested topics first (with loading screen visible)
      await _generateSuggestedTopics();

      // Generate a unique ID for the agent
      final agentId = const Uuid().v4();

      // Use persona username if available, otherwise fall back to agentName
      final displayName = state.personaUsername.isNotEmpty
          ? state.personaUsername
          : state.agentName;

      // Save profile image to file if available
      String? profileImagePath;
      if (state.profileImageData != null && state.profileImageData!.isNotEmpty) {
        profileImagePath = await _saveImageToFile(state.profileImageData!);
      }

      // Build the agent model with persona data
      final agent = AgentModel(
        id: agentId,
        title: state.agentTitle,
        agentName: displayName,
        summary: AISummaryModel(
          summary: state.personaDescription.isNotEmpty
              ? state.personaDescription
              : 'An AI agent that helps with ${state.topic}',
          important: 'Created based on your preferences: ${getAllPreferences().join(", ")}',
        ),
        preferredContent: getAllPreferences(),
        profileImagePath: profileImagePath,
        profileImageUrl: state.profileImageUrl,
        suggestedTopics: state.suggestedTopics,
        currentQuestion: state.currentQuestion,
      );

      // Save to repository
      final repository = gi<IAgentRepository>();
      await repository.create(agent);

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
    _personaService.dispose();
    _suggestedTopicsService.dispose();
    return super.close();
  }
}

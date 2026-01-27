import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/chat/models/chat_message_model.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/ai/enums/ui_function_type.dart';
import 'package:practae/shared/ai/models/ai_response.dart';
import 'package:practae/shared/ai/services/plan_chat_service.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/utils/logg.dart';
import 'package:uuid/uuid.dart';

part 'plan_chat_state.dart';

const _log = AppLog('PlanChatCubit');

class PlanChatCubit extends Cubit<PlanChatState> {
  PlanChatCubit(this._service) : super(const PlanChatState());

  final PlanChatService _service;
  StreamSubscription? _responseSubscription;

  Future<void> initialize() async {
    emit(state.copyWith(status: CubitStatus.loading));

    try {
      await _service.init();
      _listenToServiceResponses();
      emit(state.copyWith(status: CubitStatus.success));
    } catch (e, trace) {
      _log.error('initialize', 'Failed to initialize: $e', trace);
      emit(state.copyWith(status: CubitStatus.error));
    }
  }

  void _listenToServiceResponses() {
    _responseSubscription = _service.responseStream.listen(
      (response) => _handleResponse(response),
      onError: (error) {
        _log.error('_listenToServiceResponses', 'Stream error: $error');
        emit(state.copyWith(status: CubitStatus.error));
      },
    );
  }

  void _handleResponse(GeminiResponse response) {
    final uuid = const Uuid();

    // Handle text response
    if (response.text != null && response.text!.isNotEmpty) {
      final message = ChatMessageModel(id: uuid.v4(), text: response.text!, isUser: false);
      _addMessage(message);
    }

    // Handle function calls
    if (response.functionCalls.isNotEmpty) {
      for (final call in response.functionCalls) {
        _handleFunctionCall(call.name, call.args);
      }
    }
  }

  void _handleFunctionCall(String name, Map<String, dynamic> args) {
    final uuid = const Uuid();

    // Check if it's a UI function
    final uiFunctionType = UIFunctionType.fromName(name);

    if (uiFunctionType != null) {
      // Handle UI functions using the enum
      switch (uiFunctionType) {
        case UIFunctionType.showFrequencyUI:
          emit(state.copyWith(activeUIFunction: UIFunctionType.showFrequencyUI));
          final prompt = args['prompt'] as String?;
          final message = ChatMessageModel(
            id: uuid.v4(),
            text: prompt ?? 'How often would you like to learn?',
            isUser: false,
          );
          _addMessage(message);
          break;

        case UIFunctionType.showRoadmapPromptUI:
          emit(state.copyWith(activeUIFunction: UIFunctionType.showRoadmapPromptUI));
          final options = (args['options'] as List?)?.cast<String>() ?? [];
          final message = ChatMessageModel(
            id: uuid.v4(),
            text: 'Do you need a structured roadmap?',
            isUser: false,
            options: options,
          );
          _addMessage(message);
          break;

        case UIFunctionType.previewPlan:
          emit(state.copyWith(activeUIFunction: UIFunctionType.previewPlan));
          final options = (args['options'] as List?)?.cast<String>() ?? [];
          final msgText = args['message'] as String? ?? 'Here\'s your learning plan preview:';
          final message = ChatMessageModel(
            id: uuid.v4(),
            text: msgText,
            isUser: false,
            showPreview: true,
            options: options,
          );
          _addMessage(message);
          break;

        case UIFunctionType.showPersonalizeUI:
          emit(state.copyWith(activeUIFunction: UIFunctionType.showPersonalizeUI));
          final prompt = args['prompt'] as String? ?? 'Personalize your learning experience';
          final questions =
              (args['questions'] as List?)
                  ?.map((q) => Map<String, dynamic>.from(q as Map))
                  .toList() ??
              [];
          final message = ChatMessageModel(
            id: uuid.v4(),
            text: prompt,
            isUser: false,
            showPersonalizeCard: true,
            personalizeQuestions: questions,
          );
          _addMessage(message);
          break;
      }
    } else {
      // Handle data functions by name
      switch (name) {
        case 'update_title':
          _log.debug('_handleFunctionCall', 'Title updated: ${args['title']}');
          break;

        case 'update_schedule':
          _log.debug('_handleFunctionCall', 'Schedule updated: ${args['schedule']}');
          break;

        case 'create_learn_plan':
          final planId = args['planId'] as String?;
          if (planId != null) {
            emit(state.copyWith(createdPlanId: planId));
            final message = ChatMessageModel(
              id: uuid.v4(),
              text: args['message'] as String? ?? 'Plan created successfully!',
              isUser: false,
            );
            _addMessage(message);
          }
          break;

        default:
          _log.debug('_handleFunctionCall', 'Unhandled function: $name');
      }
    }
  }

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;

    final uuid = const Uuid();
    final message = ChatMessageModel(id: uuid.v4(), text: text, isUser: true);

    _addMessage(message);
    _service.sendMessage(text);
  }

  void handleOptionSelected(String option) {
    sendMessage(option);
  }

  /// Handle personalization completion from PersonalizationScreen
  void handlePersonalizationComplete(List<PersonalizeDataModel> answers) {
    // Update draft service directly
    gi<DraftPlanService>().updatePersonalization(answers);

    // Format as message to AI so it continues the flow
    final summary = answers.map((a) => '${a.question}: ${a.selectedAnswer}').join('\n');
    sendMessage('Personalization complete:\n$summary');
  }

  void _addMessage(ChatMessageModel message) {
    final messages = List<ChatMessageModel>.from(state.messages)..add(message);
    emit(state.copyWith(messages: messages));
  }

  /// Clear the active UI function after user interaction
  void clearActiveUIFunction() {
    emit(state.copyWith(clearActiveUIFunction: true));
  }

  /// Legacy method - plan is now created via CreatePlanFunction
  @Deprecated('Plan creation is now handled by CreatePlanFunction')
  Future<void> createPlan() async {
    final draft = gi<DraftPlanService>().draft;
    if (draft == null) {
      _log.error('createPlan', 'No draft plan available');
      return;
    }

    emit(state.copyWith(createdPlanId: draft.id));
    gi<DraftPlanService>().clear();
  }

  @override
  Future<void> close() {
    _responseSubscription?.cancel();
    _service.dispose();
    return super.close();
  }
}

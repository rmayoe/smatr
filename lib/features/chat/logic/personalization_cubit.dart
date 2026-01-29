import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';

part 'personalization_state.dart';

class PersonalizationCubit extends Cubit<PersonalizationState> {
  PersonalizationCubit({required List<Map<String, dynamic>> questions})
    : super(
        PersonalizationState(
          questions: questions,
          currentQuestionIndex: 0,
          selectedAnswers: const {},
        ),
      );

  void selectOption(String option) {
    final currentAnswers = List<String>.from(
      state.selectedAnswers[state.currentQuestionIndex] ?? [],
    );

    if (state.isCurrentMultiSelect) {
      // Multi-select: toggle the option
      if (currentAnswers.contains(option)) {
        currentAnswers.remove(option);
      } else {
        currentAnswers.add(option);
      }
    } else {
      // Single-select: replace
      currentAnswers.clear();
      currentAnswers.add(option);
    }

    final newAnswers = Map<int, List<String>>.from(state.selectedAnswers);
    newAnswers[state.currentQuestionIndex] = currentAnswers;
    emit(state.copyWith(selectedAnswers: newAnswers));
  }

  void addCustomOption(String option) {
    if (option.trim().isEmpty) return;
    selectOption(option.trim());
  }

  void nextQuestion() {
    if (state.currentQuestionIndex < state.questions.length - 1) {
      emit(state.copyWith(currentQuestionIndex: state.currentQuestionIndex + 1));
    }
  }

  void previousQuestion() {
    if (state.currentQuestionIndex > 0) {
      emit(state.copyWith(currentQuestionIndex: state.currentQuestionIndex - 1));
    }
  }

  bool get canProceed => state.currentSelectedAnswers.isNotEmpty;

  bool get isLastQuestion => state.currentQuestionIndex == state.questions.length - 1;

  List<PersonalizeDataModel> getCompletedAnswers() {
    final answers = <PersonalizeDataModel>[];
    for (int i = 0; i < state.questions.length; i++) {
      final q = state.questions[i];
      final selectedList = state.selectedAnswers[i] ?? [];
      if (selectedList.isNotEmpty) {
        answers.add(
          PersonalizeDataModel(
            question: q['question'] as String,
            options: (q['options'] as List).cast<String>(),
            selectedAnswers: selectedList,
            isMultiSelect: (q['multiSelect'] as bool?) ?? false,
          ),
        );
      }
    }
    return answers;
  }
}

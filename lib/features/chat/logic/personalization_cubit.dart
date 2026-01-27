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
    final newAnswers = Map<int, String>.from(state.selectedAnswers);
    newAnswers[state.currentQuestionIndex] = option;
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

  bool get canProceed => state.selectedAnswers.containsKey(state.currentQuestionIndex);

  bool get isLastQuestion => state.currentQuestionIndex == state.questions.length - 1;

  List<PersonalizeDataModel> getCompletedAnswers() {
    final answers = <PersonalizeDataModel>[];
    for (int i = 0; i < state.questions.length; i++) {
      final q = state.questions[i];
      final answer = state.selectedAnswers[i];
      if (answer != null) {
        answers.add(
          PersonalizeDataModel(
            question: q['question'] as String,
            options: (q['options'] as List).cast<String>(),
            selectedAnswer: answer,
          ),
        );
      }
    }
    return answers;
  }
}

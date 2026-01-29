part of 'personalization_cubit.dart';

class PersonalizationState with EquatableMixin {
  final List<Map<String, dynamic>> questions;
  final int currentQuestionIndex;
  final Map<int, List<String>> selectedAnswers;

  const PersonalizationState({
    required this.questions,
    required this.currentQuestionIndex,
    required this.selectedAnswers,
  });

  Map<String, dynamic> get currentQuestion => questions[currentQuestionIndex];
  String get currentQuestionText => currentQuestion['question'] as String;
  List<String> get currentOptions => (currentQuestion['options'] as List).cast<String>();
  List<String> get currentSelectedAnswers => selectedAnswers[currentQuestionIndex] ?? [];
  bool get isCurrentMultiSelect => (currentQuestion['multiSelect'] as bool?) ?? false;
  int get totalQuestions => questions.length;
  double get progress => (currentQuestionIndex + 1) / totalQuestions;

  /// Backward compatibility - returns first selected answer or null
  String? get currentSelectedAnswer =>
      currentSelectedAnswers.isNotEmpty ? currentSelectedAnswers.first : null;

  PersonalizationState copyWith({
    List<Map<String, dynamic>>? questions,
    int? currentQuestionIndex,
    Map<int, List<String>>? selectedAnswers,
  }) {
    return PersonalizationState(
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
    );
  }

  @override
  List<Object?> get props => [questions, currentQuestionIndex, selectedAnswers];
}

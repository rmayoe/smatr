import 'package:equatable/equatable.dart';

/// Model for storing personalization question and answer data
class PersonalizeDataModel with EquatableMixin {
  final String question;
  final List<String> options;
  final List<String> selectedAnswers;
  final bool isMultiSelect;

  const PersonalizeDataModel({
    required this.question,
    required this.options,
    this.selectedAnswers = const [],
    this.isMultiSelect = false,
  });

  /// Backward compatibility getter for single answer
  String? get selectedAnswer => selectedAnswers.isNotEmpty ? selectedAnswers.first : null;

  PersonalizeDataModel copyWith({
    String? question,
    List<String>? options,
    List<String>? selectedAnswers,
    bool? isMultiSelect,
  }) {
    return PersonalizeDataModel(
      question: question ?? this.question,
      options: options ?? this.options,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
      isMultiSelect: isMultiSelect ?? this.isMultiSelect,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'selectedAnswers': selectedAnswers,
      'isMultiSelect': isMultiSelect,
      // Keep for backward compatibility
      'selectedAnswer': selectedAnswer,
    };
  }

  factory PersonalizeDataModel.fromJson(Map<String, dynamic> json) {
    // Handle both old (selectedAnswer) and new (selectedAnswers) format
    List<String> answers = [];
    if (json['selectedAnswers'] != null) {
      answers = (json['selectedAnswers'] as List).cast<String>();
    } else if (json['selectedAnswer'] != null) {
      answers = [json['selectedAnswer'] as String];
    }

    return PersonalizeDataModel(
      question: json['question'] as String,
      options: (json['options'] as List).cast<String>(),
      selectedAnswers: answers,
      isMultiSelect: json['isMultiSelect'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [question, options, selectedAnswers, isMultiSelect];
}

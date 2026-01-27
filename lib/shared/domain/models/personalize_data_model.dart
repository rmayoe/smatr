import 'package:equatable/equatable.dart';

/// Model for storing personalization question and answer data
class PersonalizeDataModel with EquatableMixin {
  final String question;
  final List<String> options;
  final String? selectedAnswer;

  const PersonalizeDataModel({required this.question, required this.options, this.selectedAnswer});

  PersonalizeDataModel copyWith({String? question, List<String>? options, String? selectedAnswer}) {
    return PersonalizeDataModel(
      question: question ?? this.question,
      options: options ?? this.options,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
    );
  }

  Map<String, dynamic> toJson() {
    return {'question': question, 'options': options, 'selectedAnswer': selectedAnswer};
  }

  factory PersonalizeDataModel.fromJson(Map<String, dynamic> json) {
    return PersonalizeDataModel(
      question: json['question'] as String,
      options: (json['options'] as List).cast<String>(),
      selectedAnswer: json['selectedAnswer'] as String?,
    );
  }

  @override
  List<Object?> get props => [question, options, selectedAnswer];
}

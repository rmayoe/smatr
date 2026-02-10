import 'package:equatable/equatable.dart';

/// Model for a suggested question within a topic
class SuggestedQuestionModel with EquatableMixin {
  final String id;
  final String question;

  const SuggestedQuestionModel({required this.id, required this.question});

  SuggestedQuestionModel copyWith({String? id, String? question}) {
    return SuggestedQuestionModel(id: id ?? this.id, question: question ?? this.question);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'question': question};
  }

  factory SuggestedQuestionModel.fromJson(Map<String, dynamic> json) {
    return SuggestedQuestionModel(id: json['id'] as String, question: json['question'] as String);
  }

  @override
  List<Object?> get props => [id, question];
}

import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/models/suggested_question_model.dart';

/// Model for a suggested topic with its list of questions
class SuggestedTopicModel with EquatableMixin {
  final String id;
  final String topic;
  final List<SuggestedQuestionModel> questions;

  const SuggestedTopicModel({required this.id, required this.topic, required this.questions});

  SuggestedTopicModel copyWith({
    String? id,
    String? topic,
    List<SuggestedQuestionModel>? questions,
  }) {
    return SuggestedTopicModel(
      id: id ?? this.id,
      topic: topic ?? this.topic,
      questions: questions ?? this.questions,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'topic': topic, 'questions': questions.map((q) => q.toJson()).toList()};
  }

  factory SuggestedTopicModel.fromJson(Map<String, dynamic> json) {
    return SuggestedTopicModel(
      id: json['id'] as String,
      topic: json['topic'] as String,
      questions: (json['questions'] as List)
          .map((q) => SuggestedQuestionModel.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, topic, questions];
}

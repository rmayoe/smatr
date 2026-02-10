import 'package:hive/hive.dart';
import 'package:practae/shared/domain/entities/local/suggested_question_local_entity.dart';
import 'package:practae/shared/domain/models/suggested_topic_model.dart';

part 'suggested_topic_local_entity.g.dart';

@HiveType(typeId: 34)
class SuggestedTopicLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String topic;

  @HiveField(2)
  final List<SuggestedQuestionLocalEntity> questions;

  SuggestedTopicLocalEntity({required this.id, required this.topic, required this.questions});

  factory SuggestedTopicLocalEntity.fromModel(SuggestedTopicModel model) {
    return SuggestedTopicLocalEntity(
      id: model.id,
      topic: model.topic,
      questions: model.questions.map((q) => SuggestedQuestionLocalEntity.fromModel(q)).toList(),
    );
  }

  SuggestedTopicModel toModel() {
    return SuggestedTopicModel(
      id: id,
      topic: topic,
      questions: questions.map((q) => q.toModel()).toList(),
    );
  }
}

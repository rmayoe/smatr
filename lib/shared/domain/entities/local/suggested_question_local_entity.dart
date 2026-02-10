import 'package:hive/hive.dart';
import 'package:practae/shared/domain/models/suggested_question_model.dart';

part 'suggested_question_local_entity.g.dart';

@HiveType(typeId: 33)
class SuggestedQuestionLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String question;

  SuggestedQuestionLocalEntity({required this.id, required this.question});

  factory SuggestedQuestionLocalEntity.fromModel(SuggestedQuestionModel model) {
    return SuggestedQuestionLocalEntity(id: model.id, question: model.question);
  }

  SuggestedQuestionModel toModel() {
    return SuggestedQuestionModel(id: id, question: question);
  }
}

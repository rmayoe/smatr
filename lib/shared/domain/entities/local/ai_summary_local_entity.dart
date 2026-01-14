import 'package:hive/hive.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';

part 'ai_summary_local_entity.g.dart';

@HiveType(typeId: 22)
class AISummaryLocalEntity {
  @HiveField(0)
  final String summary;

  @HiveField(1)
  final String important;

  AISummaryLocalEntity({
    required this.summary,
    required this.important,
  });

  factory AISummaryLocalEntity.fromModel(AISummaryModel model) {
    return AISummaryLocalEntity(
      summary: model.summary,
      important: model.important,
    );
  }

  AISummaryModel toModel() {
    return AISummaryModel(
      summary: summary,
      important: important,
    );
  }
}

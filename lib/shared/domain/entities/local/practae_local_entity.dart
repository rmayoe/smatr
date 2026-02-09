import 'package:hive/hive.dart';
import 'package:practae/shared/domain/entities/local/content_local_entity.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/practae_model.dart';

part 'practae_local_entity.g.dart';

@HiveType(typeId: 10)
class PractaeLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String agentTitle;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String toLearn;

  @HiveField(4)
  final ContentLocalEntity content;

  @HiveField(5)
  final int durationMinutes;

  @HiveField(6)
  final DateTime date;

  @HiveField(7)
  final int progressIndex;

  @HiveField(8)
  final String? agentId;

  PractaeLocalEntity({
    required this.id,
    required this.agentTitle,
    required this.title,
    required this.toLearn,
    required this.content,
    required this.durationMinutes,
    required this.date,
    required this.progressIndex,
    this.agentId,
  });

  factory PractaeLocalEntity.fromModel(PractaeModel model) {
    return PractaeLocalEntity(
      id: model.id,
      agentTitle: model.agentTitle,
      title: model.title,
      toLearn: model.toLearn,
      content: ContentLocalEntity.fromModel(model.content),
      durationMinutes: model.duration.inMinutes,
      date: model.date,
      progressIndex: model.progress.index,
      agentId: model.agentId,
    );
  }

  PractaeModel toModel() {
    return PractaeModel(
      id: id,
      agentTitle: agentTitle,
      title: title,
      toLearn: toLearn,
      content: content.toModel(),
      duration: Duration(minutes: durationMinutes),
      date: date,
      progress: PractaeProgress.values[progressIndex],
      agentId: agentId,
    );
  }
}

import 'package:hive/hive.dart';
import 'package:practae/shared/domain/entities/local/ai_summary_local_entity.dart';
import 'package:practae/shared/domain/entities/local/chat_history_local_entity.dart';
import 'package:practae/shared/domain/entities/local/display_time_local_entity.dart';
import 'package:practae/shared/domain/entities/local/section_roadmap_local_entity.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';

part 'learn_plan_local_entity.g.dart';

@HiveType(typeId: 20)
class LearnPlanLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final List<ChatHistoryLocalEntity> chats;

  @HiveField(3)
  final AISummaryLocalEntity summary;

  @HiveField(4)
  final DisplayTimeLocalEntity displayTime;

  @HiveField(5)
  final String viewSummary;

  @HiveField(6)
  final List<SectionRoadmapLocalEntity> roadmap;

  @HiveField(7)
  final int streakCount;

  @HiveField(8, defaultValue: [])
  final List<String> completedRoadmapIds;

  LearnPlanLocalEntity({
    required this.id,
    required this.title,
    required this.chats,
    required this.summary,
    required this.displayTime,
    required this.viewSummary,
    required this.roadmap,
    required this.streakCount,
    this.completedRoadmapIds = const [],
  });

  factory LearnPlanLocalEntity.fromModel(LearnPlanModel model) {
    return LearnPlanLocalEntity(
      id: model.id,
      title: model.title,
      chats: model.chats.map((e) => ChatHistoryLocalEntity.fromModel(e)).toList(),
      summary: AISummaryLocalEntity.fromModel(model.summary),
      displayTime: DisplayTimeLocalEntity.fromModel(model.displayTime),
      viewSummary: model.viewSummary,
      roadmap: model.roadmap.map((e) => SectionRoadmapLocalEntity.fromModel(e)).toList(),
      streakCount: model.streakCount,
      completedRoadmapIds: model.completedRoadmapIds,
    );
  }

  LearnPlanModel toModel() {
    return LearnPlanModel(
      id: id,
      title: title,
      chats: chats.map((e) => e.toModel()).toList(),
      summary: summary.toModel(),
      displayTime: displayTime.toModel(),
      viewSummary: viewSummary,
      roadmap: roadmap.map((e) => e.toModel()).toList(),
      streakCount: streakCount,
      completedRoadmapIds: completedRoadmapIds,
    );
  }
}

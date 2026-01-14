import 'package:hive/hive.dart';
import 'package:practae/shared/domain/entities/local/roadmap_local_entity.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';

part 'section_roadmap_local_entity.g.dart';

@HiveType(typeId: 24)
class SectionRoadmapLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String desc;

  @HiveField(3)
  final List<RoadmapLocalEntity> roadmaps;

  SectionRoadmapLocalEntity({
    required this.id,
    required this.title,
    required this.desc,
    required this.roadmaps,
  });

  factory SectionRoadmapLocalEntity.fromModel(SectionRoadmapModel model) {
    return SectionRoadmapLocalEntity(
      id: model.id,
      title: model.title,
      desc: model.desc,
      roadmaps: model.roadmaps.map((e) => RoadmapLocalEntity.fromModel(e)).toList(),
    );
  }

  SectionRoadmapModel toModel() {
    return SectionRoadmapModel(
      id: id,
      title: title,
      desc: desc,
      roadmaps: roadmaps.map((e) => e.toModel()).toList(),
    );
  }
}

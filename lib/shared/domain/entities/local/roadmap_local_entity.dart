import 'package:hive/hive.dart';
import 'package:practae/shared/domain/models/roadmap_model.dart';

part 'roadmap_local_entity.g.dart';

@HiveType(typeId: 25)
class RoadmapLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String desc;

  RoadmapLocalEntity({
    required this.id,
    required this.title,
    required this.desc,
  });

  factory RoadmapLocalEntity.fromModel(RoadmapModel model) {
    return RoadmapLocalEntity(
      id: model.id,
      title: model.title,
      desc: model.desc,
    );
  }

  RoadmapModel toModel() {
    return RoadmapModel(
      id: id,
      title: title,
      desc: desc,
    );
  }
}

import 'package:hive/hive.dart';
import 'package:practae/shared/domain/models/section_model.dart';

part 'section_local_entity.g.dart';

@HiveType(typeId: 12)
class SectionLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String content;

  SectionLocalEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
  });

  factory SectionLocalEntity.fromModel(SectionModel model) {
    return SectionLocalEntity(
      id: model.id,
      title: model.title,
      description: model.description,
      content: model.content,
    );
  }

  SectionModel toModel() {
    return SectionModel(
      id: id,
      title: title,
      description: description,
      content: content,
    );
  }
}

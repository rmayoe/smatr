import 'package:hive/hive.dart';
import 'package:practae/shared/domain/entities/local/section_local_entity.dart';
import 'package:practae/shared/domain/enums/view_type.dart';
import 'package:practae/shared/domain/models/content_model.dart';

part 'content_local_entity.g.dart';

@HiveType(typeId: 11)
class ContentLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int viewTypeIndex;

  @HiveField(2)
  final List<SectionLocalEntity> sections;

  ContentLocalEntity({
    required this.id,
    required this.viewTypeIndex,
    required this.sections,
  });

  factory ContentLocalEntity.fromModel(ContentModel model) {
    return ContentLocalEntity(
      id: model.id,
      viewTypeIndex: model.viewType.index,
      sections: model.sections.map((e) => SectionLocalEntity.fromModel(e)).toList(),
    );
  }

  ContentModel toModel() {
    return ContentModel(
      id: id,
      viewType: ViewType.values[viewTypeIndex],
      sections: sections.map((e) => e.toModel()).toList(),
    );
  }
}

import 'package:hive/hive.dart';
import 'package:practae/shared/domain/models/post_content.dart';

part 'post_content_local_entity.g.dart';

@HiveType(typeId: 30)
class PostContentLocalEntity {
  @HiveField(0)
  final String text;

  @HiveField(1)
  final int index;

  PostContentLocalEntity({required this.text, required this.index});

  factory PostContentLocalEntity.fromModel(PostContent model) {
    return PostContentLocalEntity(text: model.text, index: model.index);
  }

  PostContent toModel() {
    return PostContent(text: text, index: index);
  }
}

import 'package:hive/hive.dart';
import 'package:practae/shared/domain/entities/local/section_local_entity.dart';
import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/domain/models/section_model.dart';

part 'content_local_entity.g.dart';

@HiveType(typeId: 11)
class ContentLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int contentTypeIndex;

  @HiveField(2)
  final List<SectionLocalEntity>? sections;

  @HiveField(3)
  final String? articleTitle;

  @HiveField(4)
  final String? articleBody;

  ContentLocalEntity({
    required this.id,
    required this.contentTypeIndex,
    this.sections,
    this.articleTitle,
    this.articleBody,
  });

  factory ContentLocalEntity.fromModel(ContentData model) {
    return switch (model) {
      ArticleContentData() => ContentLocalEntity(
        id: model.id,
        contentTypeIndex: ContentType.article.index,
        articleTitle: model.title,
        articleBody: model.body,
      ),
      SectionContentData() => ContentLocalEntity(
        id: model.id,
        contentTypeIndex: ContentType.section.index,
        sections: model.sections.map((e) => SectionLocalEntity.fromModel(e)).toList(),
      ),
    };
  }

  ContentData toModel() {
    final type = ContentType.values[contentTypeIndex];

    switch (type) {
      case ContentType.article:
        return ArticleContentData(id: id, title: articleTitle ?? '', body: articleBody ?? '');
      case ContentType.section:
        return SectionContentData(
          id: id,
          sections: sections?.map((e) => e.toModel()).toList() ?? <SectionModel>[],
        );
    }
  }
}

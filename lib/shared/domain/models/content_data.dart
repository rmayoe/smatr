import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/models/section_model.dart';

/// Content type discriminator for serialization
enum ContentType { article, section }

/// Sealed base class for practae content data
sealed class ContentData with EquatableMixin {
  final String id;

  const ContentData({required this.id});

  /// Get the content type for serialization
  ContentType get type;

  /// Create a copy with modified values
  ContentData copyWith({String? id});
}

/// Article-based content with a single body text
class ArticleContentData extends ContentData {
  final String title;
  final String body;

  const ArticleContentData({required super.id, required this.title, required this.body});

  @override
  ContentType get type => ContentType.article;

  @override
  ArticleContentData copyWith({String? id, String? title, String? body}) {
    return ArticleContentData(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
    );
  }

  @override
  List<Object?> get props => [id, title, body];
}

/// Section-based content with multiple sections
class SectionContentData extends ContentData {
  final List<SectionModel> sections;

  const SectionContentData({required super.id, required this.sections});

  @override
  ContentType get type => ContentType.section;

  @override
  SectionContentData copyWith({String? id, List<SectionModel>? sections}) {
    return SectionContentData(id: id ?? this.id, sections: sections ?? this.sections);
  }

  @override
  List<Object?> get props => [id, sections];
}

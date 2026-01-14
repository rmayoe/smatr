import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/enums/view_type.dart';
import 'package:practae/shared/domain/models/section_model.dart';

class ContentModel with EquatableMixin {
  final String id;
  final ViewType viewType;
  final List<SectionModel> sections;

  const ContentModel({
    required this.id,
    required this.viewType,
    required this.sections,
  });

  ContentModel copyWith({
    String? id,
    ViewType? viewType,
    List<SectionModel>? sections,
  }) {
    return ContentModel(
      id: id ?? this.id,
      viewType: viewType ?? this.viewType,
      sections: sections ?? this.sections,
    );
  }

  @override
  List<Object?> get props => [id, viewType, sections];
}

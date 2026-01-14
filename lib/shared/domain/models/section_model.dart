import 'package:equatable/equatable.dart';

class SectionModel with EquatableMixin {
  final String id;
  final String title;
  final String description;
  final String content;

  const SectionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
  });

  SectionModel copyWith({
    String? id,
    String? title,
    String? description,
    String? content,
  }) {
    return SectionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      content: content ?? this.content,
    );
  }

  @override
  List<Object?> get props => [id, title, description, content];
}

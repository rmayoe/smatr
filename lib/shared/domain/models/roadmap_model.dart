import 'package:equatable/equatable.dart';

class RoadmapModel with EquatableMixin {
  final String id;
  final String title;
  final String desc;

  const RoadmapModel({
    required this.id,
    required this.title,
    required this.desc,
  });

  RoadmapModel copyWith({
    String? id,
    String? title,
    String? desc,
  }) {
    return RoadmapModel(
      id: id ?? this.id,
      title: title ?? this.title,
      desc: desc ?? this.desc,
    );
  }

  @override
  List<Object?> get props => [id, title, desc];
}

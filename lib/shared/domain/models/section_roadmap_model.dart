import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/models/roadmap_model.dart';

class SectionRoadmapModel with EquatableMixin {
  final String id;
  final String title;
  final String desc;
  final List<RoadmapModel> roadmaps;

  const SectionRoadmapModel({
    required this.id,
    required this.title,
    required this.desc,
    required this.roadmaps,
  });

  SectionRoadmapModel copyWith({
    String? id,
    String? title,
    String? desc,
    List<RoadmapModel>? roadmaps,
  }) {
    return SectionRoadmapModel(
      id: id ?? this.id,
      title: title ?? this.title,
      desc: desc ?? this.desc,
      roadmaps: roadmaps ?? this.roadmaps,
    );
  }

  @override
  List<Object?> get props => [id, title, desc, roadmaps];
}

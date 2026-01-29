part of 'roadmap_cubit.dart';

class RoadmapState with EquatableMixin {
  final List<SectionRoadmapModel> sections;
  final int currentSectionIndex;
  final CubitStatus status;
  final String? errorMessage;

  const RoadmapState({
    this.sections = const [],
    this.currentSectionIndex = 0,
    this.status = CubitStatus.initial,
    this.errorMessage,
  });

  int get totalUnits => sections.fold(0, (sum, s) => sum + s.roadmaps.length);

  RoadmapState copyWith({
    List<SectionRoadmapModel>? sections,
    int? currentSectionIndex,
    CubitStatus? status,
    String? errorMessage,
  }) {
    return RoadmapState(
      sections: sections ?? this.sections,
      currentSectionIndex: currentSectionIndex ?? this.currentSectionIndex,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [sections, currentSectionIndex, status, errorMessage];
}

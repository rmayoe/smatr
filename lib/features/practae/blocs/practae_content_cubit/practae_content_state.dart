part of 'practae_content_cubit.dart';

enum PractaeContentStatus { initial, loading, loaded, error }

class PractaeContentState extends Equatable {
  final PractaeModel? practae;
  final PractaeContentStatus status;
  final int currentSectionIndex;
  final Set<String> completedSectionIds;
  final String? errorMessage;

  const PractaeContentState({
    this.practae,
    this.status = PractaeContentStatus.initial,
    this.currentSectionIndex = 0,
    this.completedSectionIds = const {},
    this.errorMessage,
  });

  /// Returns true if all sections have been completed
  bool get allSectionsCompleted {
    final content = practae?.content;
    if (content is! SectionContentData) return false;
    return completedSectionIds.length >= content.sections.length;
  }

  /// Returns the current section (for section content)
  SectionModel? get currentSection {
    final content = practae?.content;
    if (content is! SectionContentData) return null;
    if (currentSectionIndex >= content.sections.length) return null;
    return content.sections[currentSectionIndex];
  }

  PractaeContentState copyWith({
    PractaeModel? practae,
    PractaeContentStatus? status,
    int? currentSectionIndex,
    Set<String>? completedSectionIds,
    String? errorMessage,
  }) {
    return PractaeContentState(
      practae: practae ?? this.practae,
      status: status ?? this.status,
      currentSectionIndex: currentSectionIndex ?? this.currentSectionIndex,
      completedSectionIds: completedSectionIds ?? this.completedSectionIds,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    practae,
    status,
    currentSectionIndex,
    completedSectionIds,
    errorMessage,
  ];
}

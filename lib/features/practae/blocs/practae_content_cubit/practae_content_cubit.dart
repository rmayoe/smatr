import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/domain/models/practae_model.dart';
import 'package:practae/shared/domain/models/section_model.dart';

part 'practae_content_state.dart';

class PractaeContentCubit extends Cubit<PractaeContentState> {
  final PractaeRepository _practaeRepository;

  PractaeContentCubit(this._practaeRepository) : super(const PractaeContentState());

  /// Load a practae by its ID
  Future<void> loadPractae(String practaeId) async {
    emit(state.copyWith(status: PractaeContentStatus.loading));

    try {
      final practae = await _practaeRepository.get(practaeId);

      if (practae == null) {
        emit(state.copyWith(status: PractaeContentStatus.error, errorMessage: 'Practae not found'));
        return;
      }

      emit(
        state.copyWith(
          practae: practae,
          status: PractaeContentStatus.loaded,
          currentSectionIndex: 0,
          completedSectionIds: {},
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: PractaeContentStatus.error, errorMessage: e.toString()));
    }
  }

  /// Select a specific section by index (for section content)
  void selectSection(int index) {
    final content = state.practae?.content;
    if (content is! SectionContentData) return;
    if (index < 0 || index >= content.sections.length) return;

    emit(state.copyWith(currentSectionIndex: index));
  }

  /// Mark a section as completed
  void markSectionCompleted(String sectionId) {
    final updatedCompletedIds = {...state.completedSectionIds, sectionId};
    emit(state.copyWith(completedSectionIds: updatedCompletedIds));

    // Auto-advance to next section if available
    final content = state.practae?.content;
    if (content is SectionContentData) {
      final nextIndex = state.currentSectionIndex + 1;
      if (nextIndex < content.sections.length) {
        emit(state.copyWith(currentSectionIndex: nextIndex));
      }
    }
  }

  /// Check if a section is completed
  bool isSectionCompleted(String sectionId) {
    return state.completedSectionIds.contains(sectionId);
  }
}

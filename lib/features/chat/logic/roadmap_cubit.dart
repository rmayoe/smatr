import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';

part 'roadmap_state.dart';

/// Cubit for managing roadmap viewing state.
/// Note: AI handles all roadmap modifications via chat - this cubit is read-only for display.
class RoadmapCubit extends Cubit<RoadmapState> {
  RoadmapCubit() : super(const RoadmapState());

  final _draftService = gi<DraftPlanService>();

  /// Load sections from draft plan
  void loadFromDraft() {
    final draft = _draftService.draft;
    if (draft != null) {
      emit(state.copyWith(sections: draft.roadmap, status: CubitStatus.success));
    }
  }

  /// Refresh sections from draft (called after AI updates roadmap)
  void refreshFromDraft() {
    loadFromDraft();
  }

  /// Update a single section by index (called after AI edits a section)
  void updateSection(int index, SectionRoadmapModel section) {
    if (index < 0 || index >= state.sections.length) return;

    final updatedSections = List<SectionRoadmapModel>.from(state.sections);
    updatedSections[index] = section;
    emit(state.copyWith(sections: updatedSections));
  }

  /// Update current page/section index for PageView navigation
  void setCurrentSection(int index) {
    emit(state.copyWith(currentSectionIndex: index));
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/agent/services/draft_agent_service.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';

part 'roadmap_state.dart';

/// Cubit for managing roadmap viewing state.
/// Note: AI handles all roadmap modifications via chat - this cubit is read-only for display.
class RoadmapCubit extends Cubit<RoadmapState> {
  RoadmapCubit() : super(const RoadmapState());

  final _draftService = gi<DraftAgentService>();

  /// Load sections from draft - no roadmap in agents, just return empty
  void loadFromDraft() {
    // Agents don't have roadmaps - this cubit is deprecated
    emit(state.copyWith(sections: [], status: CubitStatus.success));
  }

  /// Refresh sections from draft (deprecated for agents)
  void refreshFromDraft() {
    loadFromDraft();
  }

  /// Update a single section by index (deprecated for agents)
  void updateSection(int index, SectionRoadmapModel section) {
    // No-op for agents
  }

  /// Update current page/section index for PageView navigation
  void setCurrentSection(int index) {
    emit(state.copyWith(currentSectionIndex: index));
  }
}

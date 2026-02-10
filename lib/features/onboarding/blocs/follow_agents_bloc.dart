import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/agent/data/recommended_agents_data.dart';
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:uuid/uuid.dart';

part 'follow_agents_state.dart';

class FollowAgentsBloc extends Cubit<FollowAgentsState> {
  FollowAgentsBloc()
    : super(const FollowAgentsState(selectedIndices: {}, status: CubitStatus.initial));

  final _repo = gi<IAgentRepository>();

  static const int minRequired = 5;

  void toggleSelection(int index) {
    final newSet = Set<int>.from(state.selectedIndices);
    if (newSet.contains(index)) {
      newSet.remove(index);
    } else {
      newSet.add(index);
    }
    emit(state.copyWith(selectedIndices: newSet));
  }

  bool get canProceed => state.selectedIndices.length >= minRequired;

  /// Create agents from all selected recommended agents
  Future<void> createSelectedAgents() async {
    emit(state.copyWith(status: CubitStatus.loading));

    try {
      for (final index in state.selectedIndices) {
        final data = recommendedAgents[index];
        final agent = AgentModel(
          id: const Uuid().v4(),
          title: data.title,
          agentName: data.agentName,
          summary: AISummaryModel(summary: data.summaryText, important: data.importantText),
          preferredContent: data.preferredContent,
          personalization: data.personalization,
          profileImageUrl: data.profileImageUrl,
          suggestedTopics: data.suggestedTopics,
          isRetired: false,
        );
        await _repo.create(agent);
      }
      emit(state.copyWith(status: CubitStatus.success));
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error));
    }
  }
}

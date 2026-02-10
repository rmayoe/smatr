import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/agent/data/recommended_agents_data.dart';
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:uuid/uuid.dart';

part 'agent_state.dart';

class AgentBloc extends Cubit<AgentState> {
  AgentBloc() : super(const AgentState(agents: [], status: CubitStatus.initial));

  final _repo = gi<IAgentRepository>();

  Future<void> loadAgents() async {
    emit(state.copyWith(status: CubitStatus.loading));
    final agents = _repo.getAll();
    emit(state.copyWith(agents: agents, status: CubitStatus.success));
  }

  Future<void> createAgent(AgentModel agent) async {
    await _repo.create(agent);
    await loadAgents();
  }

  Future<void> updateAgent(AgentModel agent) async {
    await _repo.update(agent);
    await loadAgents();
  }

  Future<void> deleteAgent(String id) async {
    await _repo.delete(id);
    await loadAgents();
  }

  List<AgentModel> getActiveAgents() {
    return state.agents.where((a) => !a.isRetired).toList();
  }

  List<AgentModel> getRetiredAgents() {
    return state.agents.where((a) => a.isRetired).toList();
  }

  /// Create agent from recommended agent template
  Future<void> createFromRecommended(RecommendedAgentData data) async {
    final agent = AgentModel(
      id: const Uuid().v4(),
      title: data.title,
      agentName: data.agentName,
      summary: AISummaryModel(summary: data.summaryText, important: data.importantText),
      preferredContent: data.preferredContent,
      personalization: data.personalization,
      profileImageUrl: data.profileImageUrl,
      isRetired: false,
    );
    await _repo.create(agent);
    await loadAgents();
  }
}

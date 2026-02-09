part of 'agent_bloc.dart';

class AgentState with EquatableMixin {
  final List<AgentModel> agents;
  final CubitStatus status;

  const AgentState({required this.agents, this.status = CubitStatus.initial});

  @override
  List<Object?> get props => [agents, status];

  AgentState copyWith({List<AgentModel>? agents, CubitStatus? status}) {
    return AgentState(agents: agents ?? this.agents, status: status ?? this.status);
  }
}

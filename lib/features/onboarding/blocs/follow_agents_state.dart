part of 'follow_agents_bloc.dart';

class FollowAgentsState with EquatableMixin {
  final Set<int> selectedIndices;
  final CubitStatus status;

  const FollowAgentsState({required this.selectedIndices, required this.status});

  FollowAgentsState copyWith({Set<int>? selectedIndices, CubitStatus? status}) {
    return FollowAgentsState(
      selectedIndices: selectedIndices ?? this.selectedIndices,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [selectedIndices, status];
}

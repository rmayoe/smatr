part of 'learn_plan_bloc.dart';

class LearnPlanState with EquatableMixin {
  final List<LearnPlanModel> plans;
  final CubitStatus status;

  const LearnPlanState({
    required this.plans,
    this.status = CubitStatus.initial,
  });

  @override
  List<Object?> get props => [plans, status];

  LearnPlanState copyWith({
    List<LearnPlanModel>? plans,
    CubitStatus? status,
  }) {
    return LearnPlanState(
      plans: plans ?? this.plans,
      status: status ?? this.status,
    );
  }
}

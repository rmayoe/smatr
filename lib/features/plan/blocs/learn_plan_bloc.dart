import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/shared/data/repositories/learn_plan_repository.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';

part 'learn_plan_state.dart';

class LearnPlanBloc extends Cubit<LearnPlanState> {
  LearnPlanBloc()
      : super(const LearnPlanState(
          plans: [],
          status: CubitStatus.initial,
        ));

  final _repo = gi<LearnPlanRepository>();

  Future<void> loadPlans() async {
    emit(state.copyWith(status: CubitStatus.loading));
    final plans = _repo.getAll();
    emit(state.copyWith(plans: plans, status: CubitStatus.success));
  }

  Future<void> createPlan(LearnPlanModel plan) async {
    await _repo.create(plan);
    await loadPlans();
  }

  Future<void> deletePlan(String id) async {
    await _repo.delete(id);
    await loadPlans();
  }
}

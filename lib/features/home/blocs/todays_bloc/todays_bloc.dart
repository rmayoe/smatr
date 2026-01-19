import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/practae_model.dart';

part 'todays_state.dart';

class TodaysBloc extends Cubit<TodaysState> {
  TodaysBloc()
    : super(
        const TodaysState(
          currentPractae: [],
          upcomingPractae: [],
          pastPractae: [],
          status: CubitStatus.initial,
        ),
      );

  final _repo = gi<PractaeRepository>();

  Future<void> loadTodaysSections() async {
    emit(state.copyWith(status: CubitStatus.loading));

    final allPractae = _repo.getAll();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Filter current practae (today's date, time has passed)
    final current = allPractae.where((p) {
      final practaeDate = DateTime(p.date.year, p.date.month, p.date.day);
      final isSameDay = practaeDate.isAtSameMomentAs(today);
      final hasStarted = p.date.isBefore(now);

      return isSameDay &&
          hasStarted &&
          (p.progress == PractaeProgress.inProgress || p.progress == PractaeProgress.notStarted);
    }).toList();

    // Filter upcoming practae (today's date, time hasn't passed)
    final upcoming = allPractae.where((p) {
      final practaeDate = DateTime(p.date.year, p.date.month, p.date.day);
      final isSameDay = practaeDate.isAtSameMomentAs(today);
      final notStarted = p.date.isAfter(now);

      return isSameDay &&
          notStarted &&
          (p.progress == PractaeProgress.inProgress || p.progress == PractaeProgress.notStarted);
    }).toList();

    // Filter past practae (before today)
    final past = allPractae.where((p) {
      final practaeDate = DateTime(p.date.year, p.date.month, p.date.day);
      return practaeDate.isBefore(today) &&
          (p.progress == PractaeProgress.inProgress || p.progress == PractaeProgress.notStarted);
    }).toList();

    emit(
      state.copyWith(
        currentPractae: current,
        upcomingPractae: upcoming,
        pastPractae: past,
        status: CubitStatus.success,
      ),
    );
  }
}

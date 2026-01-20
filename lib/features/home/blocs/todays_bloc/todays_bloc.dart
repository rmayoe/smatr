import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/practae_model.dart';
import 'package:practae/shared/services/practae_generation_service.dart';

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
  final _generationService = gi<PractaeGenerationService>();

  /// Load today's sections from pre-generated practae in storage.
  /// Practae are already preloaded by PractaeGenerationService.
  Future<void> loadTodaysSections() async {
    emit(state.copyWith(status: CubitStatus.loading));

    // Ensure all plans have their upcoming practae (handles staleness)
    await _generationService.ensureAllPlansHaveUpcomingPractae();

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

    // Filter upcoming practae (today's date, time hasn't passed OR future dates)
    final upcoming = allPractae.where((p) {
      final practaeDate = DateTime(p.date.year, p.date.month, p.date.day);
      final isTodayOrFuture = !practaeDate.isBefore(today);
      final isSameDay = practaeDate.isAtSameMomentAs(today);
      final notStartedYet = p.date.isAfter(now);

      // Today but not started yet, or future dates
      return (isSameDay && notStartedYet || (!isSameDay && isTodayOrFuture)) &&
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

  /// Mark a practae as completed and generate the next one for the same plan.
  Future<void> completePractae(PractaeModel practae) async {
    // Update practae status to completed
    final updatedPractae = practae.copyWith(progress: PractaeProgress.completed);
    await _repo.update(updatedPractae);

    // Generate next practae for the same plan
    await _generationService.onPractaeCompleted(updatedPractae);

    // Refresh the sections
    await loadTodaysSections();
  }

  /// Mark a practae as in progress.
  Future<void> startPractae(PractaeModel practae) async {
    final updatedPractae = practae.copyWith(progress: PractaeProgress.inProgress);
    await _repo.update(updatedPractae);
    await loadTodaysSections();
  }
}

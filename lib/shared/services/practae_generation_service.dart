import 'package:practae/shared/data/repositories/learn_plan_repository.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';
import 'package:practae/shared/domain/models/practae_model.dart';
import 'package:uuid/uuid.dart';

/// Service responsible for pre-generating practae items based on LearnPlan schedules.
/// Uses a preload approach: each LearnPlan always has exactly one upcoming practae pre-generated.
class PractaeGenerationService {
  final PractaeRepository _practaeRepo;
  final LearnPlanRepository _planRepo;

  PractaeGenerationService(this._practaeRepo, this._planRepo);

  /// Ensure all plans have their upcoming practae pre-generated.
  /// Call this on app startup to preload all practae.
  Future<void> ensureAllPlansHaveUpcomingPractae() async {
    final allPlans = _planRepo.getAll();

    for (final plan in allPlans) {
      await ensurePlanHasUpcomingPractae(plan.id);
    }
  }

  /// Ensure a specific plan has an upcoming practae pre-generated.
  /// If one already exists and is still valid, does nothing.
  /// If none exists or existing is stale, generates a new one.
  Future<void> ensurePlanHasUpcomingPractae(String planId) async {
    final plan = await _planRepo.get(planId);
    if (plan == null) return;

    final existing = _practaeRepo.getUpcomingForPlan(planId);

    if (existing != null) {
      // Check if existing practae is stale (date has passed but not completed)
      final now = DateTime.now();
      final practaeDate = DateTime(existing.date.year, existing.date.month, existing.date.day);
      final today = DateTime(now.year, now.month, now.day);

      if (practaeDate.isBefore(today)) {
        // Stale practae - delete and regenerate
        await _practaeRepo.delete(existing.id);
      } else {
        // Valid upcoming practae exists, no action needed
        return;
      }
    }

    // Generate new practae for this plan
    await _generatePractaeForPlan(plan);
  }

  /// Called when a practae is marked as completed.
  /// Generates the next practae for the same plan.
  Future<void> onPractaeCompleted(PractaeModel completedPractae) async {
    if (completedPractae.learnPlanId == null) return;

    // Generate next practae for this plan
    await ensurePlanHasUpcomingPractae(completedPractae.learnPlanId!);
  }

  /// Called when a plan's schedule is changed.
  /// Deletes existing upcoming practae and generates new one with correct date.
  Future<void> onScheduleChanged(String planId) async {
    // Delete existing upcoming practae for this plan
    final existing = _practaeRepo.getUpcomingForPlan(planId);
    if (existing != null) {
      await _practaeRepo.delete(existing.id);
    }

    // Generate new one with updated schedule
    await ensurePlanHasUpcomingPractae(planId);
  }

  /// Called when a plan is deleted.
  /// Removes all associated practae.
  Future<void> onPlanDeleted(String planId) async {
    await _practaeRepo.deleteAllForPlan(planId);
  }

  /// Generate a new practae for a specific plan
  Future<void> _generatePractaeForPlan(LearnPlanModel plan) async {
    final schedule = plan.displayTime.schedule;
    final nextDate = schedule.getNextScheduledDate(DateTime.now());

    // Get content from roadmap or fallback to summary
    final content = _getContentFromPlan(plan);
    final toLearn = _getToLearnFromPlan(plan);

    final practae = PractaeModel(
      id: const Uuid().v4(),
      title: plan.title,
      toLearn: toLearn,
      content: content,
      duration: const Duration(minutes: 15), // Default duration
      date: nextDate,
      progress: PractaeProgress.notStarted,
      learnPlanId: plan.id,
    );

    await _practaeRepo.create(practae);
  }
}

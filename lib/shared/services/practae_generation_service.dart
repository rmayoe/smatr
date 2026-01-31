import 'package:practae/shared/ai/services/practae_content_service.dart';
import 'package:practae/shared/data/repositories/learn_plan_repository.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';
import 'package:practae/shared/domain/models/practae_model.dart';
import 'package:practae/shared/utils/logg.dart';
import 'package:uuid/uuid.dart';

const _log = AppLog('PractaeGenerationService');

/// Service responsible for pre-generating practae items based on LearnPlan schedules.
/// Uses a preload approach: each LearnPlan always has exactly one upcoming practae pre-generated.
class PractaeGenerationService {
  final IPractaeRepository _practaeRepo;
  final ILearnPlanRepository _planRepo;
  final IPractaeContentService _contentService;
  bool _generatingInProgress = false;

  PractaeGenerationService(this._practaeRepo, this._planRepo, this._contentService);

  Future<void> ensureAllPlansHaveUpcomingPractae() async {
    if (_generatingInProgress) return;
    _generatingInProgress = true;

    final allPlans = _planRepo.getAll();
    print('#--> all ${allPlans.length}');

    for (final plan in allPlans) {
      await ensurePlanHasUpcomingPractae(plan.id);
    }
    _generatingInProgress = false;
  }

  /// Ensure a specific plan has an upcoming practae pre-generated.
  /// If any incomplete practae exists (past or future), does nothing.
  /// Only generates new practae when all previous ones are completed.
  Future<void> ensurePlanHasUpcomingPractae(String planId) async {
    final plan = await _planRepo.get(planId);
    if (plan == null) return;

    // Check for ANY incomplete practae (regardless of date - past or future)
    final existingIncomplete = _practaeRepo.getIncompletePractaeForPlan(planId);

    if (existingIncomplete != null) {
      // Incomplete practae exists (could be past or future), don't generate new one
      // User must complete the existing one first
      _log.debug(
        'ensurePlanHasUpcomingPractae',
        'Plan $planId has incomplete practae ${existingIncomplete.id}, skipping generation',
      );
      return;
    }

    // No incomplete practae exists, generate new one for this plan
    await _generatePractaeForPlan(plan);
  }

  /// Called when a practae is marked as completed.
  /// Updates plan's completedRoadmapIds and generates the next practae.
  Future<void> onPractaeCompleted(PractaeModel completedPractae) async {
    if (completedPractae.learnPlanId == null) return;

    // Update plan's completed roadmap IDs
    if (completedPractae.roadmapId != null) {
      final plan = await _planRepo.get(completedPractae.learnPlanId!);
      if (plan != null && !plan.completedRoadmapIds.contains(completedPractae.roadmapId)) {
        final updatedPlan = plan.copyWith(
          completedRoadmapIds: [...plan.completedRoadmapIds, completedPractae.roadmapId!],
        );
        await _planRepo.update(updatedPlan);
        _log.debug('onPractaeCompleted', 'Updated completedRoadmapIds for plan ${plan.id}');
      }
    }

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

  /// Generate a new practae for a specific plan using AI content generation
  Future<void> _generatePractaeForPlan(LearnPlanModel plan) async {
    final schedule = plan.displayTime.schedule;
    final nextDate = schedule.getNextScheduledDate(DateTime.now());

    try {
      // Generate content using AI (knows which items are completed)
      _log.debug(
        '_generatePractaeForPlan',
        'Generating AI content for plan: ${plan.title}, next date: ${nextDate.toString().split(' ')[0]}',
      );

      final contentResult = await _contentService.generateContent(
        planTitle: plan.title,
        planSummary: plan.viewSummary,
        roadmap: plan.roadmap,
        completedRoadmapIds: plan.completedRoadmapIds,
      );

      final practae = PractaeModel(
        id: const Uuid().v4(),
        planTitle: plan.title,
        title: contentResult.title,
        toLearn: contentResult.toLearn,
        content: contentResult.content,
        duration: contentResult.duration,
        date: nextDate,
        progress: PractaeProgress.notStarted,
        learnPlanId: plan.id,
        roadmapId: contentResult.roadmapId,
      );

      await _practaeRepo.create(practae);
      _log.debug('_generatePractaeForPlan', 'Created practae: ${practae.title}');
    } catch (e) {
      // Fallback to basic content if AI fails
      _log.error('_generatePractaeForPlan', 'AI generation failed, using fallback: $e');
      await _generateFallbackPractae(plan, nextDate);
    }
  }

  /// Generate fallback practae content when AI fails
  Future<void> _generateFallbackPractae(LearnPlanModel plan, DateTime nextDate) async {
    // Find next uncompleted roadmap item
    String? nextRoadmapId;
    String title = plan.title;
    String toLearn = 'Continue your learning journey';

    for (final section in plan.roadmap) {
      for (final item in section.roadmaps) {
        if (!plan.completedRoadmapIds.contains(item.id)) {
          nextRoadmapId = item.id;
          title = item.title;
          toLearn = 'Learn about ${item.title}';
          break;
        }
      }
      if (nextRoadmapId != null) break;
    }

    // Create fallback content
    final content = ArticleContentData(
      id: const Uuid().v4(),
      title: title,
      body:
          'Content for $title will be available soon. '
          'In the meantime, review your previous learning materials and practice what you\'ve learned.',
    );

    final practae = PractaeModel(
      id: const Uuid().v4(),
      planTitle: plan.title,
      title: title,
      toLearn: toLearn,
      content: content,
      duration: const Duration(minutes: 15),
      date: nextDate,
      progress: PractaeProgress.notStarted,
      learnPlanId: plan.id,
      roadmapId: nextRoadmapId,
    );

    await _practaeRepo.create(practae);
  }
}

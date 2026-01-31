import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/chat_history_model.dart';
import 'package:practae/shared/domain/models/display_time_model.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';
import 'package:practae/shared/domain/models/roadmap_model.dart';
import 'package:practae/shared/domain/models/schedule_config.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';

/// Test fixtures for creating LearnPlanModel instances
class LearnPlanFixtures {
  LearnPlanFixtures._();

  /// Creates a basic LearnPlanModel with sensible defaults
  static LearnPlanModel create({
    String id = 'plan-1',
    String title = 'Test Plan',
    List<ChatHistoryModel>? chats,
    AISummaryModel? summary,
    DisplayTimeModel? displayTime,
    String viewSummary = 'Daily • 30 days',
    List<SectionRoadmapModel>? roadmap,
    int streakCount = 0,
    List<String> completedRoadmapIds = const [],
  }) {
    return LearnPlanModel(
      id: id,
      title: title,
      chats: chats ?? [],
      summary: summary ?? createSummary(),
      displayTime: displayTime ?? createDisplayTime(),
      viewSummary: viewSummary,
      roadmap: roadmap ?? createDefaultRoadmap(),
      streakCount: streakCount,
      completedRoadmapIds: completedRoadmapIds,
    );
  }

  /// Creates a plan with some completed roadmap items
  static LearnPlanModel createWithCompletedItems({
    String id = 'plan-1',
    List<String> completedRoadmapIds = const ['roadmap-1'],
  }) {
    return create(id: id, completedRoadmapIds: completedRoadmapIds);
  }

  /// Creates default AI summary
  static AISummaryModel createSummary({
    String summary = 'A test learning plan',
    String important = 'Focus on fundamentals',
  }) {
    return AISummaryModel(summary: summary, important: important);
  }

  /// Creates display time configuration
  static DisplayTimeModel createDisplayTime({
    DateTime? startDateTime,
    ScheduleConfig? schedule,
    DateTime? endDate,
  }) {
    return DisplayTimeModel(
      startDateTime: startDateTime ?? DateTime.now(),
      schedule: schedule ?? ScheduleConfig.daily(),
      endDate: endDate ?? DateTime.now().add(const Duration(days: 30)),
    );
  }

  /// Creates default roadmap with sections
  static List<SectionRoadmapModel> createDefaultRoadmap() {
    return [
      SectionRoadmapModel(
        id: 'section-1',
        title: 'Getting Started',
        desc: 'Introduction and basics',
        roadmaps: [
          RoadmapModel(id: 'roadmap-1', title: 'Introduction', desc: 'Learn the basics'),
          RoadmapModel(id: 'roadmap-2', title: 'Setup', desc: 'Set up your environment'),
        ],
      ),
      SectionRoadmapModel(
        id: 'section-2',
        title: 'Advanced Topics',
        desc: 'Deep dive into concepts',
        roadmaps: [
          RoadmapModel(id: 'roadmap-3', title: 'Advanced Topic 1', desc: 'Learn advanced concepts'),
          RoadmapModel(id: 'roadmap-4', title: 'Advanced Topic 2', desc: 'More advanced concepts'),
        ],
      ),
    ];
  }

  /// Creates an empty roadmap
  static List<SectionRoadmapModel> createEmptyRoadmap() => [];
}

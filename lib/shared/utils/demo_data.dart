import 'package:practae/shared/domain/enums/chat_type.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/chat_history_model.dart';
import 'package:practae/shared/domain/models/display_time_model.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';
import 'package:practae/shared/domain/models/roadmap_model.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';
import 'package:uuid/uuid.dart';

class DemoData {
  static LearnPlanModel createDemoLearnPlan() {
    final uuid = const Uuid();
    return LearnPlanModel(
      id: uuid.v4(),
      title: 'Learn Flutter Basics',
      chats: [
        ChatHistoryModel(
          id: uuid.v4(),
          chatType: ChatType.user,
          message: 'I want to learn Flutter',
        ),
        ChatHistoryModel(
          id: uuid.v4(),
          chatType: ChatType.ai,
          message: 'Great choice! Let me create a learning plan for you.',
        ),
      ],
      summary: const AISummaryModel(
        summary: 'A comprehensive guide to Flutter development',
        important: 'Focus on widgets and state management',
      ),
      displayTime: DisplayTimeModel(
        startDateTime: DateTime.now(),
        recurrenceRule: 'FREQ=DAILY',
        endDate: DateTime.now().add(const Duration(days: 30)),
      ),
      viewSummary: 'Everyday • 30 days',
      roadmap: [
        SectionRoadmapModel(
          id: uuid.v4(),
          title: 'Getting Started',
          desc: 'Setup and basics',
          roadmaps: [
            RoadmapModel(
              id: uuid.v4(),
              title: 'Install Flutter SDK',
              desc: 'Download and configure Flutter',
            ),
            RoadmapModel(
              id: uuid.v4(),
              title: 'Create First App',
              desc: 'Build hello world app',
            ),
          ],
        ),
        SectionRoadmapModel(
          id: uuid.v4(),
          title: 'Widgets Deep Dive',
          desc: 'Understanding Flutter widgets',
          roadmaps: [
            RoadmapModel(
              id: uuid.v4(),
              title: 'Stateless Widgets',
              desc: 'Immutable UI components',
            ),
            RoadmapModel(
              id: uuid.v4(),
              title: 'Stateful Widgets',
              desc: 'Dynamic UI with state',
            ),
          ],
        ),
      ],
      streakCount: 0,
    );
  }
}

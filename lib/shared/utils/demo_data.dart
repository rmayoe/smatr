import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:uuid/uuid.dart';

class DemoData {
  static AgentModel createDemoAgent() {
    final uuid = const Uuid();
    return AgentModel(
      id: uuid.v4(),
      title: 'Learn Flutter Basics',
      agentName: 'FlutterLearner',
      summary: const AISummaryModel(
        summary: 'A comprehensive guide to Flutter development',
        important: 'Focus on widgets and state management',
      ),
      preferredContent: ['articles', 'video tutorials', 'hands-on projects'],
      personalization: null,
      isRetired: false,
    );
  }
}

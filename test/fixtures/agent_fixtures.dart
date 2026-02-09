import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';

/// Test fixtures for creating AgentModel instances
class AgentFixtures {
  AgentFixtures._();

  /// Creates a basic AgentModel with sensible defaults
  static AgentModel create({
    String id = 'agent-1',
    String title = 'Test Agent',
    String? agentName,
    AISummaryModel? summary,
    List<String> preferredContent = const ['Articles', 'Videos'],
    List<PersonalizeDataModel>? personalization,
    bool isRetired = false,
  }) {
    return AgentModel(
      id: id,
      title: title,
      agentName: agentName ?? '@${title.replaceAll(' ', '')}',
      summary: summary ?? createSummary(),
      preferredContent: preferredContent,
      personalization: personalization,
      isRetired: isRetired,
    );
  }

  /// Creates a retired agent
  static AgentModel createRetired({String id = 'agent-retired', String title = 'Retired Agent'}) {
    return create(id: id, title: title, isRetired: true);
  }

  /// Creates an agent with personalization data
  static AgentModel createWithPersonalization({
    String id = 'agent-personalized',
    String title = 'Personalized Agent',
    List<PersonalizeDataModel>? personalization,
  }) {
    return create(
      id: id,
      title: title,
      personalization: personalization ?? createDefaultPersonalization(),
    );
  }

  /// Creates default AI summary
  static AISummaryModel createSummary({
    String summary = 'A test learning agent',
    String important = 'Focus on fundamentals',
  }) {
    return AISummaryModel(summary: summary, important: important);
  }

  /// Creates default personalization data
  static List<PersonalizeDataModel> createDefaultPersonalization() {
    return [
      PersonalizeDataModel(
        question: 'What is your experience level?',
        options: ['Beginner', 'Intermediate', 'Advanced'],
        selectedAnswers: ['Intermediate'],
      ),
      PersonalizeDataModel(
        question: 'What are your goals?',
        options: ['Learn basics', 'Learn best practices', 'Master advanced topics'],
        selectedAnswers: ['Learn best practices'],
      ),
    ];
  }
}

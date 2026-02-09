/// Model for a single question with options
class AgentQuestion {
  final String questionText;
  final List<String> options;
  final bool isMultiSelect;

  const AgentQuestion({
    required this.questionText,
    required this.options,
    this.isMultiSelect = true,
  });

  factory AgentQuestion.fromJson(Map<String, dynamic> json) {
    return AgentQuestion(
      questionText: json['questionText'] as String? ?? '',
      options: (json['options'] as List<dynamic>?)?.cast<String>() ?? [],
      isMultiSelect: json['isMultiSelect'] as bool? ?? true,
    );
  }
}

/// Response model for agent creation from AI - includes all questions upfront
class AgentCreationResponse {
  final String agentName;
  final String agentTitle;
  final List<AgentQuestion> questions;

  const AgentCreationResponse({
    required this.agentName,
    required this.agentTitle,
    required this.questions,
  });

  factory AgentCreationResponse.fromJson(Map<String, dynamic> json) {
    final questionsJson = json['questions'] as List<dynamic>? ?? [];
    return AgentCreationResponse(
      agentName: json['agentName'] as String? ?? '',
      agentTitle: json['agentTitle'] as String? ?? '',
      questions: questionsJson
          .map((q) => AgentQuestion.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }
}

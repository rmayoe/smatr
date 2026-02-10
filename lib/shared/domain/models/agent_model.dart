import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/domain/models/suggested_question_model.dart';
import 'package:practae/shared/domain/models/suggested_topic_model.dart';

class AgentModel with EquatableMixin {
  final String id;
  final String title;
  final String agentName; // Social media username for the agent
  final AISummaryModel summary;
  final List<String> preferredContent;
  final List<PersonalizeDataModel>? personalization;
  final bool isRetired;
  final String? profileImagePath; // File path to AI-generated profile image
  final String? profileImageUrl; // Fallback Unsplash URL

  // Suggested topics and questions (nullable for backward compatibility)
  final List<SuggestedTopicModel>? suggestedTopics;
  final SuggestedQuestionModel? currentQuestion;

  // Questions that have been answered (never ask again)
  final List<String> answeredQuestions;

  const AgentModel({
    required this.id,
    required this.title,
    required this.agentName,
    required this.summary,
    required this.preferredContent,
    this.personalization,
    this.isRetired = false,
    this.profileImagePath,
    this.profileImageUrl,
    this.suggestedTopics,
    this.currentQuestion,
    this.answeredQuestions = const [],
  });

  /// Returns true if agent has a profile image file
  bool get hasProfileImage => profileImagePath != null && profileImagePath!.isNotEmpty;

  /// Get profile image file (check exists before using)
  File? get profileImageFile => profileImagePath != null ? File(profileImagePath!) : null;

  /// Get all unanswered questions from suggested topics
  List<SuggestedQuestionModel> getUnansweredQuestions() {
    if (suggestedTopics == null || suggestedTopics!.isEmpty) return [];

    final allQuestions = suggestedTopics!.expand((topic) => topic.questions).toList();

    return allQuestions.where((q) => !answeredQuestions.contains(q.id)).toList();
  }

  AgentModel copyWith({
    String? id,
    String? title,
    String? agentName,
    AISummaryModel? summary,
    List<String>? preferredContent,
    List<PersonalizeDataModel>? personalization,
    bool? isRetired,
    String? profileImagePath,
    String? profileImageUrl,
    List<SuggestedTopicModel>? suggestedTopics,
    SuggestedQuestionModel? currentQuestion,
    List<String>? answeredQuestions,
  }) {
    return AgentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      agentName: agentName ?? this.agentName,
      summary: summary ?? this.summary,
      preferredContent: preferredContent ?? this.preferredContent,
      personalization: personalization ?? this.personalization,
      isRetired: isRetired ?? this.isRetired,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      suggestedTopics: suggestedTopics ?? this.suggestedTopics,
      currentQuestion: currentQuestion ?? this.currentQuestion,
      answeredQuestions: answeredQuestions ?? this.answeredQuestions,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    agentName,
    summary,
    preferredContent,
    personalization,
    isRetired,
    profileImagePath,
    profileImageUrl,
    suggestedTopics,
    currentQuestion,
    answeredQuestions,
  ];
}

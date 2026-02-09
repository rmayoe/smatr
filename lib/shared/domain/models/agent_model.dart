import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:practae/shared/domain/models/ai_summary_model.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';

class AgentModel with EquatableMixin {
  final String id;
  final String title;
  final String agentName; // Social media username for the agent
  final AISummaryModel summary;
  final List<String> preferredContent;
  final List<PersonalizeDataModel>? personalization;
  final bool isRetired;
  final String? profileImagePath; // File path to AI-generated profile image
  final String? profileImageUrl;  // Fallback Unsplash URL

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
  });

  /// Returns true if agent has a profile image file
  bool get hasProfileImage => profileImagePath != null && profileImagePath!.isNotEmpty;

  /// Get profile image file (check exists before using)
  File? get profileImageFile => profileImagePath != null ? File(profileImagePath!) : null;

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
  ];
}

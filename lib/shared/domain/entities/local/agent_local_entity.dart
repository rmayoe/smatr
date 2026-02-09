import 'package:hive/hive.dart';
import 'package:practae/shared/domain/entities/local/ai_summary_local_entity.dart';
import 'package:practae/shared/domain/entities/local/personalize_data_local_entity.dart';
import 'package:practae/shared/domain/models/agent_model.dart';

part 'agent_local_entity.g.dart';

@HiveType(typeId: 21)
class AgentLocalEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final AISummaryLocalEntity summary;

  @HiveField(3)
  final List<String> preferredContent;

  @HiveField(4)
  final List<PersonalizeDataLocalEntity>? personalization;

  @HiveField(5)
  final bool isRetired;

  @HiveField(6, defaultValue: 'Untitled')
  final String agentName; // Social media username for the agent

  // Profile image fields (nullable for backward compatibility)
  @HiveField(7)
  final String? profileImagePath; // File path to AI-generated image

  @HiveField(8)
  final String? profileImageUrl; // Fallback Unsplash URL

  AgentLocalEntity({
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

  factory AgentLocalEntity.fromModel(AgentModel model) {
    return AgentLocalEntity(
      id: model.id,
      title: model.title,
      agentName: model.agentName,
      summary: AISummaryLocalEntity.fromModel(model.summary),
      preferredContent: model.preferredContent,
      personalization: model.personalization
          ?.map((e) => PersonalizeDataLocalEntity.fromModel(e))
          .toList(),
      isRetired: model.isRetired,
      profileImagePath: model.profileImagePath,
      profileImageUrl: model.profileImageUrl,
    );
  }

  AgentModel toModel() {
    return AgentModel(
      id: id,
      title: title,
      agentName: agentName,
      summary: summary.toModel(),
      preferredContent: preferredContent,
      personalization: personalization?.map((e) => e.toModel()).toList(),
      isRetired: isRetired,
      profileImagePath: profileImagePath,
      profileImageUrl: profileImageUrl,
    );
  }
}

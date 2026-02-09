import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';

/// Service to manage the draft agent being created through onboarding
class DraftAgentService {
  AgentModel? _draftAgent;

  /// Update the draft agent
  void updateDraft(AgentModel agent) {
    _draftAgent = agent;
  }

  /// Get the current draft agent
  AgentModel? get draft => _draftAgent;

  /// Clear the draft agent
  void clear() {
    _draftAgent = null;
  }

  /// Check if a draft exists
  bool get hasDraft => _draftAgent != null;

  /// Update personalization data
  void updatePersonalization(List<PersonalizeDataModel> personalization) {
    if (_draftAgent == null) return;
    _draftAgent = _draftAgent!.copyWith(personalization: personalization);
  }

  /// Update preferred content
  void updatePreferredContent(List<String> content) {
    if (_draftAgent == null) return;
    _draftAgent = _draftAgent!.copyWith(preferredContent: content);
  }
}

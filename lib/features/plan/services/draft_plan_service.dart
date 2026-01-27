import 'package:practae/shared/domain/models/learn_plan_model.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';

/// Service to manage the draft plan being created through AI chat
class DraftPlanService {
  LearnPlanModel? _draftPlan;

  /// Update the draft plan
  void updateDraft(LearnPlanModel plan) {
    _draftPlan = plan;
  }

  /// Get the current draft plan
  LearnPlanModel? get draft => _draftPlan;

  /// Clear the draft plan
  void clear() {
    _draftPlan = null;
  }

  /// Check if a draft exists
  bool get hasDraft => _draftPlan != null;

  /// Update personalization data
  void updatePersonalization(List<PersonalizeDataModel> personalization) {
    if (_draftPlan == null) return;
    _draftPlan = _draftPlan!.copyWith(personalization: personalization);
  }
}

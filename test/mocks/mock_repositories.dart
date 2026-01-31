import 'package:practae/shared/ai/models/practae_content_result.dart';
import 'package:practae/shared/ai/services/practae_content_service.dart';
import 'package:practae/shared/data/repositories/learn_plan_repository.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';
import 'package:practae/shared/domain/models/practae_model.dart';
import 'package:practae/shared/domain/models/section_roadmap_model.dart';

// ============================================================================
// MANUAL MOCKS
// These implement the app interfaces for testing without Hive/Firebase.
// ============================================================================

/// Mock implementation of IPractaeRepository
class MockPractaeRepository implements IPractaeRepository {
  PractaeModel? _incompletePractaeToReturn;
  PractaeModel? _upcomingPractaeToReturn;
  final List<PractaeModel> _allPractae = [];
  final List<PractaeModel> _createdPractae = [];
  final List<String> _deletedIds = [];
  final List<String> _deletedPlanIds = [];

  // Stub setters
  void stubGetIncompletePractaeForPlan(PractaeModel? practae) {
    _incompletePractaeToReturn = practae;
  }

  void stubGetUpcomingForPlan(PractaeModel? practae) {
    _upcomingPractaeToReturn = practae;
  }

  void stubGetAll(List<PractaeModel> practae) {
    _allPractae.clear();
    _allPractae.addAll(practae);
  }

  // Verification getters
  List<PractaeModel> get createdPractae => List.unmodifiable(_createdPractae);
  List<String> get deletedIds => List.unmodifiable(_deletedIds);
  List<String> get deletedPlanIds => List.unmodifiable(_deletedPlanIds);

  bool wasCreateCalled() => _createdPractae.isNotEmpty;
  bool wasDeleteCalled(String id) => _deletedIds.contains(id);
  bool wasDeleteAllForPlanCalled(String planId) => _deletedPlanIds.contains(planId);

  // Reset for between tests
  void reset() {
    _incompletePractaeToReturn = null;
    _upcomingPractaeToReturn = null;
    _allPractae.clear();
    _createdPractae.clear();
    _deletedIds.clear();
    _deletedPlanIds.clear();
  }

  @override
  PractaeModel? getIncompletePractaeForPlan(String learnPlanId) {
    return _incompletePractaeToReturn;
  }

  @override
  PractaeModel? getUpcomingForPlan(String learnPlanId) {
    return _upcomingPractaeToReturn;
  }

  @override
  Future<void> create(PractaeModel practae) async {
    _createdPractae.add(practae);
    _allPractae.add(practae);
  }

  @override
  Future<void> delete(String id) async {
    _deletedIds.add(id);
    _allPractae.removeWhere((p) => p.id == id);
  }

  @override
  Future<void> deleteAllForPlan(String learnPlanId) async {
    _deletedPlanIds.add(learnPlanId);
    _allPractae.removeWhere((p) => p.learnPlanId == learnPlanId);
  }
}

/// Mock implementation of ILearnPlanRepository
class MockLearnPlanRepository implements ILearnPlanRepository {
  final Map<String, LearnPlanModel> _plans = {};
  final List<LearnPlanModel> _updatedPlans = [];

  // Stub methods
  void stubGet(String id, LearnPlanModel? plan) {
    if (plan != null) {
      _plans[id] = plan;
    } else {
      _plans.remove(id);
    }
  }

  void stubGetAll(List<LearnPlanModel> plans) {
    _plans.clear();
    for (final plan in plans) {
      _plans[plan.id] = plan;
    }
  }

  // Verification getters
  List<LearnPlanModel> get updatedPlans => List.unmodifiable(_updatedPlans);
  bool wasUpdateCalled() => _updatedPlans.isNotEmpty;

  LearnPlanModel? getLastUpdatedPlan() {
    return _updatedPlans.isNotEmpty ? _updatedPlans.last : null;
  }

  // Reset for between tests
  void reset() {
    _plans.clear();
    _updatedPlans.clear();
  }

  @override
  LearnPlanModel? get(String id) => _plans[id];

  @override
  List<LearnPlanModel> getAll() => _plans.values.toList();

  @override
  Future<void> update(LearnPlanModel plan) async {
    _plans[plan.id] = plan;
    _updatedPlans.add(plan);
  }
}

/// Mock implementation of IPractaeContentService
class MockPractaeContentService implements IPractaeContentService {
  PractaeContentResult? _contentResult;
  Exception? _exceptionToThrow;
  int generateContentCallCount = 0;

  void stubGenerateContent(PractaeContentResult result) {
    _contentResult = result;
    _exceptionToThrow = null;
  }

  void stubGenerateContentError(Exception exception) {
    _exceptionToThrow = exception;
    _contentResult = null;
  }

  void reset() {
    _contentResult = null;
    _exceptionToThrow = null;
    generateContentCallCount = 0;
  }

  @override
  Future<PractaeContentResult> generateContent({
    required String planTitle,
    required String planSummary,
    required List<SectionRoadmapModel> roadmap,
    required List<String> completedRoadmapIds,
  }) async {
    generateContentCallCount++;

    if (_exceptionToThrow != null) {
      throw _exceptionToThrow!;
    }

    return _contentResult ?? _createDefaultResult();
  }

  PractaeContentResult _createDefaultResult() {
    return PractaeContentResult(
      roadmapId: 'default-roadmap',
      title: 'Default Title',
      toLearn: 'Default learning',
      duration: const Duration(minutes: 15),
      content: ArticleContentData(
        id: 'default-content',
        title: 'Default Article',
        body: 'Default body content',
      ),
    );
  }

  Future<void> init() async {}

  void dispose() {}
}

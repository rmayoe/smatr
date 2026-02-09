import 'package:practae/shared/ai/models/practae_content_result.dart';
import 'package:practae/shared/ai/services/practae_content_service.dart';
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/domain/models/practae_model.dart';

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
  final List<String> _deletedAgentIds = [];

  // Stub setters
  void stubGetIncompletePractaeForAgent(PractaeModel? practae) {
    _incompletePractaeToReturn = practae;
  }

  void stubGetUpcomingForAgent(PractaeModel? practae) {
    _upcomingPractaeToReturn = practae;
  }

  void stubGetAll(List<PractaeModel> practae) {
    _allPractae.clear();
    _allPractae.addAll(practae);
  }

  // Verification getters
  List<PractaeModel> get createdPractae => List.unmodifiable(_createdPractae);
  List<String> get deletedIds => List.unmodifiable(_deletedIds);
  List<String> get deletedAgentIds => List.unmodifiable(_deletedAgentIds);

  bool wasCreateCalled() => _createdPractae.isNotEmpty;
  bool wasDeleteCalled(String id) => _deletedIds.contains(id);
  bool wasDeleteAllForAgentCalled(String agentId) => _deletedAgentIds.contains(agentId);

  // Reset for between tests
  void reset() {
    _incompletePractaeToReturn = null;
    _upcomingPractaeToReturn = null;
    _allPractae.clear();
    _createdPractae.clear();
    _deletedIds.clear();
    _deletedAgentIds.clear();
  }

  @override
  PractaeModel? getIncompletePractaeForAgent(String agentId) {
    return _incompletePractaeToReturn;
  }

  @override
  PractaeModel? getUpcomingForAgent(String agentId) {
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
  Future<void> deleteAllForAgent(String agentId) async {
    _deletedAgentIds.add(agentId);
    _allPractae.removeWhere((p) => p.agentId == agentId);
  }
}

/// Mock implementation of IAgentRepository
class MockAgentRepository implements IAgentRepository {
  final Map<String, AgentModel> _agents = {};
  final List<AgentModel> _createdAgents = [];
  final List<AgentModel> _updatedAgents = [];
  final List<String> _deletedIds = [];

  // Stub methods
  void stubGet(String id, AgentModel? agent) {
    if (agent != null) {
      _agents[id] = agent;
    } else {
      _agents.remove(id);
    }
  }

  void stubGetAll(List<AgentModel> agents) {
    _agents.clear();
    for (final agent in agents) {
      _agents[agent.id] = agent;
    }
  }

  // Verification getters
  List<AgentModel> get createdAgents => List.unmodifiable(_createdAgents);
  List<AgentModel> get updatedAgents => List.unmodifiable(_updatedAgents);
  List<String> get deletedIds => List.unmodifiable(_deletedIds);
  bool wasCreateCalled() => _createdAgents.isNotEmpty;
  bool wasUpdateCalled() => _updatedAgents.isNotEmpty;

  // Reset for between tests
  void reset() {
    _agents.clear();
    _createdAgents.clear();
    _updatedAgents.clear();
    _deletedIds.clear();
  }

  @override
  AgentModel? get(String id) => _agents[id];

  @override
  List<AgentModel> getAll() => _agents.values.toList();

  @override
  List<AgentModel> getActive() => _agents.values.where((a) => !a.isRetired).toList();

  @override
  List<AgentModel> getRetired() => _agents.values.where((a) => a.isRetired).toList();

  @override
  Future<void> create(AgentModel agent) async {
    _createdAgents.add(agent);
    _agents[agent.id] = agent;
  }

  @override
  Future<void> update(AgentModel agent) async {
    _updatedAgents.add(agent);
    _agents[agent.id] = agent;
  }

  @override
  Future<void> delete(String id) async {
    _deletedIds.add(id);
    _agents.remove(id);
  }
}

/// Mock implementation of IPractaeContentService
class MockPractaeContentService implements IPractaeContentService {
  PractaeContentResult? _contentResult;
  Exception? _exceptionToThrow;
  int generateContentCallCount = 0;

  void stubGenerateAgentContent(PractaeContentResult result) {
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
  Future<PractaeContentResult> generateAgentContent({
    required String agentTitle,
    required String agentSummary,
    required List<String> preferredContent,
    List<PersonalizeDataModel>? personalization,
  }) async {
    generateContentCallCount++;

    if (_exceptionToThrow != null) {
      throw _exceptionToThrow!;
    }

    return _contentResult ?? _createDefaultResult();
  }

  PractaeContentResult _createDefaultResult() {
    return PractaeContentResult(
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

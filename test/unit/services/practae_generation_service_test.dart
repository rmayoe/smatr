import 'package:flutter_test/flutter_test.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/services/practae_generation_service.dart';

import '../../fixtures/agent_fixtures.dart';
import '../../fixtures/content_result_fixtures.dart';
import '../../fixtures/practae_fixtures.dart';
import '../../mocks/mock_repositories.dart';

void main() {
  late PractaeGenerationService service;
  late MockPractaeRepository mockPractaeRepo;
  late MockAgentRepository mockAgentRepo;
  late MockPractaeContentService mockContentService;

  setUp(() {
    mockPractaeRepo = MockPractaeRepository();
    mockAgentRepo = MockAgentRepository();
    mockContentService = MockPractaeContentService();
    service = PractaeGenerationService(mockPractaeRepo, mockAgentRepo, mockContentService);
  });

  tearDown(() {
    mockPractaeRepo.reset();
    mockAgentRepo.reset();
    mockContentService.reset();
  });

  group('ensureAgentHasUpcomingPractae', () {
    test('should NOT generate when incomplete practae exists', () async {
      // Arrange
      final agent = AgentFixtures.create(id: 'agent-1');
      final incompletePractae = PractaeFixtures.create(
        id: 'existing-practae',
        agentId: 'agent-1',
        progress: PractaeProgress.notStarted,
      );

      mockAgentRepo.stubGet('agent-1', agent);
      mockPractaeRepo.stubGetIncompletePractaeForAgent(incompletePractae);

      // Act
      await service.ensureAgentHasUpcomingPractae('agent-1');

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isFalse);
      expect(mockContentService.generateContentCallCount, equals(0));
    });

    test('should NOT generate when in-progress practae exists', () async {
      // Arrange
      final agent = AgentFixtures.create(id: 'agent-1');
      final inProgressPractae = PractaeFixtures.createInProgress(
        id: 'in-progress-practae',
        agentId: 'agent-1',
      );

      mockAgentRepo.stubGet('agent-1', agent);
      mockPractaeRepo.stubGetIncompletePractaeForAgent(inProgressPractae);

      // Act
      await service.ensureAgentHasUpcomingPractae('agent-1');

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isFalse);
    });

    test('should generate new practae when NO incomplete practae exists', () async {
      // Arrange
      final agent = AgentFixtures.create(id: 'agent-1');
      final contentResult = ContentResultFixtures.create(title: 'Generated Title');

      mockAgentRepo.stubGet('agent-1', agent);
      mockPractaeRepo.stubGetIncompletePractaeForAgent(null);
      mockContentService.stubGenerateAgentContent(contentResult);

      // Act
      await service.ensureAgentHasUpcomingPractae('agent-1');

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isTrue);
      expect(mockPractaeRepo.createdPractae.length, equals(1));

      final created = mockPractaeRepo.createdPractae.first;
      expect(created.title, equals('Generated Title'));
      expect(created.agentId, equals('agent-1'));
      expect(created.progress, equals(PractaeProgress.notStarted));
    });

    test('should use fallback content when AI generation fails', () async {
      // Arrange
      final agent = AgentFixtures.create(id: 'agent-1', title: 'Test Agent');

      mockAgentRepo.stubGet('agent-1', agent);
      mockPractaeRepo.stubGetIncompletePractaeForAgent(null);
      mockContentService.stubGenerateContentError(Exception('AI failed'));

      // Act
      await service.ensureAgentHasUpcomingPractae('agent-1');

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isTrue);
      expect(mockPractaeRepo.createdPractae.length, equals(1));

      final created = mockPractaeRepo.createdPractae.first;
      // Fallback uses agent title
      expect(created.title, equals('Test Agent'));
    });

    test('should do nothing when agent does not exist', () async {
      // Arrange
      mockAgentRepo.stubGet('nonexistent', null);

      // Act
      await service.ensureAgentHasUpcomingPractae('nonexistent');

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isFalse);
    });
  });

  group('onPractaeCompleted', () {
    test('should generate next practae for the agent', () async {
      // Arrange
      final agent = AgentFixtures.create(id: 'agent-1');
      final completedPractae = PractaeFixtures.createCompleted(
        id: 'completed-practae',
        agentId: 'agent-1',
      );
      final contentResult = ContentResultFixtures.create();

      mockAgentRepo.stubGet('agent-1', agent);
      mockPractaeRepo.stubGetIncompletePractaeForAgent(null);
      mockContentService.stubGenerateAgentContent(contentResult);

      // Act
      await service.onPractaeCompleted(completedPractae);

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isTrue);
    });

    test('should do nothing when agentId is null', () async {
      // Arrange
      final completedPractae = PractaeFixtures.createCompleted(
        id: 'completed-practae',
        agentId: null,
      );

      // Act
      await service.onPractaeCompleted(completedPractae);

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isFalse);
    });
  });

  group('onAgentDeleted', () {
    test('should delete all practae for the agent', () async {
      // Act
      await service.onAgentDeleted('agent-1');

      // Assert
      expect(mockPractaeRepo.wasDeleteAllForAgentCalled('agent-1'), isTrue);
    });
  });

  group('ensureAllAgentsHaveUpcomingPractae', () {
    test('should generate practae for all active agents without incomplete practae', () async {
      // Arrange
      final agent1 = AgentFixtures.create(id: 'agent-1', title: 'Agent 1');
      final agent2 = AgentFixtures.create(id: 'agent-2', title: 'Agent 2');
      final contentResult = ContentResultFixtures.create();

      mockAgentRepo.stubGetAll([agent1, agent2]);
      mockAgentRepo.stubGet('agent-1', agent1);
      mockAgentRepo.stubGet('agent-2', agent2);
      mockPractaeRepo.stubGetIncompletePractaeForAgent(null);
      mockContentService.stubGenerateAgentContent(contentResult);

      // Act
      await service.ensureAllAgentsHaveUpcomingPractae();

      // Assert
      expect(mockPractaeRepo.createdPractae.length, equals(2));
    });

    test('should skip agents that already have incomplete practae', () async {
      // Arrange
      final agent1 = AgentFixtures.create(id: 'agent-1', title: 'Agent 1');
      final incompletePractae = PractaeFixtures.create(
        id: 'incomplete',
        agentId: 'agent-1',
        progress: PractaeProgress.notStarted,
      );

      mockAgentRepo.stubGetAll([agent1]);
      mockAgentRepo.stubGet('agent-1', agent1);
      mockPractaeRepo.stubGetIncompletePractaeForAgent(incompletePractae);

      // Act
      await service.ensureAllAgentsHaveUpcomingPractae();

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isFalse);
    });

    test('should skip retired agents', () async {
      // Arrange
      final retiredAgent = AgentFixtures.createRetired(id: 'agent-retired');
      final activeAgent = AgentFixtures.create(id: 'agent-active');
      final contentResult = ContentResultFixtures.create();

      mockAgentRepo.stubGetAll([retiredAgent, activeAgent]);
      mockAgentRepo.stubGet('agent-retired', retiredAgent);
      mockAgentRepo.stubGet('agent-active', activeAgent);
      mockPractaeRepo.stubGetIncompletePractaeForAgent(null);
      mockContentService.stubGenerateAgentContent(contentResult);

      // Act
      await service.ensureAllAgentsHaveUpcomingPractae();

      // Assert
      // Only active agent should have practae generated
      expect(mockPractaeRepo.createdPractae.length, equals(1));
      expect(mockPractaeRepo.createdPractae.first.agentId, equals('agent-active'));
    });
  });
}

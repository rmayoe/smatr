import 'package:flutter_test/flutter_test.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/services/practae_generation_service.dart';

import '../../fixtures/content_result_fixtures.dart';
import '../../fixtures/learn_plan_fixtures.dart';
import '../../fixtures/practae_fixtures.dart';
import '../../mocks/mock_repositories.dart';

void main() {
  late PractaeGenerationService service;
  late MockPractaeRepository mockPractaeRepo;
  late MockLearnPlanRepository mockPlanRepo;
  late MockPractaeContentService mockContentService;

  setUp(() {
    mockPractaeRepo = MockPractaeRepository();
    mockPlanRepo = MockLearnPlanRepository();
    mockContentService = MockPractaeContentService();
    service = PractaeGenerationService(mockPractaeRepo, mockPlanRepo, mockContentService);
  });

  tearDown(() {
    mockPractaeRepo.reset();
    mockPlanRepo.reset();
    mockContentService.reset();
  });

  group('ensurePlanHasUpcomingPractae', () {
    test('should NOT generate when incomplete practae exists', () async {
      // Arrange
      final plan = LearnPlanFixtures.create(id: 'plan-1');
      final incompletePractae = PractaeFixtures.create(
        id: 'existing-practae',
        learnPlanId: 'plan-1',
        progress: PractaeProgress.notStarted,
      );

      mockPlanRepo.stubGet('plan-1', plan);
      mockPractaeRepo.stubGetIncompletePractaeForPlan(incompletePractae);

      // Act
      await service.ensurePlanHasUpcomingPractae('plan-1');

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isFalse);
      expect(mockContentService.generateContentCallCount, equals(0));
    });

    test('should NOT generate when in-progress practae exists', () async {
      // Arrange
      final plan = LearnPlanFixtures.create(id: 'plan-1');
      final inProgressPractae = PractaeFixtures.createInProgress(
        id: 'in-progress-practae',
        learnPlanId: 'plan-1',
      );

      mockPlanRepo.stubGet('plan-1', plan);
      mockPractaeRepo.stubGetIncompletePractaeForPlan(inProgressPractae);

      // Act
      await service.ensurePlanHasUpcomingPractae('plan-1');

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isFalse);
    });

    test('should generate new practae when NO incomplete practae exists', () async {
      // Arrange
      final plan = LearnPlanFixtures.create(id: 'plan-1');
      final contentResult = ContentResultFixtures.create(
        roadmapId: 'roadmap-1',
        title: 'Generated Title',
      );

      mockPlanRepo.stubGet('plan-1', plan);
      mockPractaeRepo.stubGetIncompletePractaeForPlan(null);
      mockContentService.stubGenerateContent(contentResult);

      // Act
      await service.ensurePlanHasUpcomingPractae('plan-1');

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isTrue);
      expect(mockPractaeRepo.createdPractae.length, equals(1));

      final created = mockPractaeRepo.createdPractae.first;
      expect(created.title, equals('Generated Title'));
      expect(created.learnPlanId, equals('plan-1'));
      expect(created.progress, equals(PractaeProgress.notStarted));
    });

    test('should use fallback content when AI generation fails', () async {
      // Arrange
      final plan = LearnPlanFixtures.create(id: 'plan-1');

      mockPlanRepo.stubGet('plan-1', plan);
      mockPractaeRepo.stubGetIncompletePractaeForPlan(null);
      mockContentService.stubGenerateContentError(Exception('AI failed'));

      // Act
      await service.ensurePlanHasUpcomingPractae('plan-1');

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isTrue);
      expect(mockPractaeRepo.createdPractae.length, equals(1));

      final created = mockPractaeRepo.createdPractae.first;
      // Fallback uses first roadmap item title
      expect(created.title, equals('Introduction'));
    });

    test('should do nothing when plan does not exist', () async {
      // Arrange
      mockPlanRepo.stubGet('nonexistent', null);

      // Act
      await service.ensurePlanHasUpcomingPractae('nonexistent');

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isFalse);
    });
  });

  group('onPractaeCompleted', () {
    test('should update plan completedRoadmapIds and generate next practae', () async {
      // Arrange
      final plan = LearnPlanFixtures.create(id: 'plan-1', completedRoadmapIds: []);
      final completedPractae = PractaeFixtures.createCompleted(
        id: 'completed-practae',
        learnPlanId: 'plan-1',
        roadmapId: 'roadmap-1',
      );
      final contentResult = ContentResultFixtures.create(roadmapId: 'roadmap-2');

      mockPlanRepo.stubGet('plan-1', plan);
      mockPractaeRepo.stubGetIncompletePractaeForPlan(null);
      mockContentService.stubGenerateContent(contentResult);

      // Act
      await service.onPractaeCompleted(completedPractae);

      // Assert
      expect(mockPlanRepo.wasUpdateCalled(), isTrue);

      final updatedPlan = mockPlanRepo.getLastUpdatedPlan();
      expect(updatedPlan!.completedRoadmapIds, contains('roadmap-1'));

      // Should also generate next practae
      expect(mockPractaeRepo.wasCreateCalled(), isTrue);
    });

    test('should NOT duplicate roadmapId in completedRoadmapIds', () async {
      // Arrange
      final plan = LearnPlanFixtures.create(
        id: 'plan-1',
        completedRoadmapIds: ['roadmap-1'], // Already completed
      );
      final completedPractae = PractaeFixtures.createCompleted(
        id: 'completed-practae',
        learnPlanId: 'plan-1',
        roadmapId: 'roadmap-1', // Same roadmap
      );

      mockPlanRepo.stubGet('plan-1', plan);
      mockPractaeRepo.stubGetIncompletePractaeForPlan(null);
      mockContentService.stubGenerateContent(ContentResultFixtures.create());

      // Act
      await service.onPractaeCompleted(completedPractae);

      // Assert - should NOT update plan since roadmapId already completed
      expect(
        mockPlanRepo.updatedPlans.where(
          (p) => p.completedRoadmapIds.where((id) => id == 'roadmap-1').length > 1,
        ),
        isEmpty,
      );
    });

    test('should do nothing when learnPlanId is null', () async {
      // Arrange
      final completedPractae = PractaeFixtures.createCompleted(
        id: 'completed-practae',
        learnPlanId: null,
      );

      // Act
      await service.onPractaeCompleted(completedPractae);

      // Assert
      expect(mockPlanRepo.wasUpdateCalled(), isFalse);
      expect(mockPractaeRepo.wasCreateCalled(), isFalse);
    });
  });

  group('onScheduleChanged', () {
    test('should delete existing upcoming practae and generate new one', () async {
      // Arrange
      final plan = LearnPlanFixtures.create(id: 'plan-1');
      final existingUpcoming = PractaeFixtures.create(id: 'old-upcoming', learnPlanId: 'plan-1');
      final contentResult = ContentResultFixtures.create();

      mockPlanRepo.stubGet('plan-1', plan);
      mockPractaeRepo.stubGetUpcomingForPlan(existingUpcoming);
      mockPractaeRepo.stubGetIncompletePractaeForPlan(null);
      mockContentService.stubGenerateContent(contentResult);

      // Act
      await service.onScheduleChanged('plan-1');

      // Assert
      expect(mockPractaeRepo.wasDeleteCalled('old-upcoming'), isTrue);
      expect(mockPractaeRepo.wasCreateCalled(), isTrue);
    });

    test('should only generate new practae when no existing upcoming', () async {
      // Arrange
      final plan = LearnPlanFixtures.create(id: 'plan-1');
      final contentResult = ContentResultFixtures.create();

      mockPlanRepo.stubGet('plan-1', plan);
      mockPractaeRepo.stubGetUpcomingForPlan(null);
      mockPractaeRepo.stubGetIncompletePractaeForPlan(null);
      mockContentService.stubGenerateContent(contentResult);

      // Act
      await service.onScheduleChanged('plan-1');

      // Assert
      expect(mockPractaeRepo.deletedIds, isEmpty);
      expect(mockPractaeRepo.wasCreateCalled(), isTrue);
    });
  });

  group('onPlanDeleted', () {
    test('should delete all practae for the plan', () async {
      // Arrange - no specific setup needed

      // Act
      await service.onPlanDeleted('plan-1');

      // Assert
      expect(mockPractaeRepo.wasDeleteAllForPlanCalled('plan-1'), isTrue);
    });
  });

  group('ensureAllPlansHaveUpcomingPractae', () {
    test('should generate practae for all plans without incomplete practae', () async {
      // Arrange
      final plan1 = LearnPlanFixtures.create(id: 'plan-1', title: 'Plan 1');
      final plan2 = LearnPlanFixtures.create(id: 'plan-2', title: 'Plan 2');
      final contentResult = ContentResultFixtures.create();

      mockPlanRepo.stubGetAll([plan1, plan2]);
      mockPlanRepo.stubGet('plan-1', plan1);
      mockPlanRepo.stubGet('plan-2', plan2);
      mockPractaeRepo.stubGetIncompletePractaeForPlan(null);
      mockContentService.stubGenerateContent(contentResult);

      // Act
      await service.ensureAllPlansHaveUpcomingPractae();

      // Assert
      expect(mockPractaeRepo.createdPractae.length, equals(2));
    });

    test('should skip plans that already have incomplete practae', () async {
      // Arrange
      final plan1 = LearnPlanFixtures.create(id: 'plan-1', title: 'Plan 1');
      final incompletePractae = PractaeFixtures.create(
        id: 'incomplete',
        learnPlanId: 'plan-1',
        progress: PractaeProgress.notStarted,
      );

      mockPlanRepo.stubGetAll([plan1]);
      mockPlanRepo.stubGet('plan-1', plan1);
      mockPractaeRepo.stubGetIncompletePractaeForPlan(incompletePractae);

      // Act
      await service.ensureAllPlansHaveUpcomingPractae();

      // Assert
      expect(mockPractaeRepo.wasCreateCalled(), isFalse);
    });
  });
}

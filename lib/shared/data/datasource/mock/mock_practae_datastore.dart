import 'package:hive/hive.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/domain/entities/local/content_local_entity.dart';
import 'package:practae/shared/domain/entities/local/practae_local_entity.dart';
import 'package:practae/shared/domain/entities/local/section_local_entity.dart';

class MockPractaeDatastore extends DatastoreBox<PractaeLocalEntity> {
  MockPractaeDatastore(Box<PractaeLocalEntity> box) : super(DatastoreDataString.practae.name, box);

  @override
  Future<void> create(String key, PractaeLocalEntity value) async {
    // Mock implementation - do nothing
  }

  @override
  Future<void> update(String key, PractaeLocalEntity value) async {
    // Mock implementation - do nothing
  }

  @override
  Future<void> delete(String key) async {
    // Mock implementation - do nothing
  }

  @override
  PractaeLocalEntity? get(dynamic key, {PractaeLocalEntity? defaultValue}) {
    // Return first mock entity
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentTime = today.add(Duration(hours: now.hour - 1));

    return _mockPractaeEntity(
      id: '1',
      title: 'Mock Practae',
      toLearn: 'Mock learning content',
      date: currentTime,
      durationMinutes: 30,
    );
  }

  @override
  List<PractaeLocalEntity> getAll() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Current: today, 1 hour ago (has started)
    final currentTime = today.add(Duration(hours: now.hour - 1));

    // Upcoming: today, 2 hours from now (hasn't started)
    final upcomingTime = today.add(Duration(hours: now.hour + 2));

    // Past: yesterday
    final pastDate = today.subtract(const Duration(days: 1));

    return [
      // Current practae
      _mockPractaeEntity(
        id: '1',
        title: 'Morning Meditation',
        toLearn: 'Focus on breathing and mindfulness',
        date: currentTime,
        durationMinutes: 30,
      ),
      _mockPractaeEntity(
        id: '2',
        title: 'Code Review Session',
        toLearn: 'Review pull requests and provide feedback',
        date: currentTime.add(const Duration(minutes: 15)),
        durationMinutes: 45,
      ),

      // Upcoming practae
      _mockPractaeEntity(
        id: '3',
        title: 'Team Meeting',
        toLearn: 'Discuss project milestones and next steps',
        date: upcomingTime,
        durationMinutes: 60,
      ),
      _mockPractaeEntity(
        id: '4',
        title: 'Exercise Routine',
        toLearn: 'Full body workout and stretching',
        date: upcomingTime.add(const Duration(hours: 1)),
        durationMinutes: 45,
      ),

      // Past practae
      _mockPractaeEntity(
        id: '5',
        title: 'Yesterday\'s Study',
        toLearn: 'Learn new programming concepts',
        date: pastDate.add(const Duration(hours: 9)),
        durationMinutes: 90,
      ),
      _mockPractaeEntity(
        id: '6',
        title: 'Reading Session',
        toLearn: 'Read technical documentation',
        date: pastDate.add(const Duration(hours: 14)),
        durationMinutes: 30,
      ),
    ];
  }

  PractaeLocalEntity _mockPractaeEntity({
    required String id,
    required String title,
    required String toLearn,
    required DateTime date,
    required int durationMinutes,
  }) {
    return PractaeLocalEntity(
      id: id,
      agentTitle: 'Mock Agent',
      title: title,
      toLearn: toLearn,
      content: ContentLocalEntity(
        id: 'content_$id',
        contentTypeIndex: 1, // section type
        sections: [
          SectionLocalEntity(
            id: 'section_1',
            title: 'Section for $title',
            description: 'Practice session details',
            content: 'Detailed content for this practice session',
          ),
        ],
      ),
      durationMinutes: durationMinutes,
      date: date,
      progressIndex: 0, // notStarted
    );
  }
}

import 'dart:async';

import 'package:hive/hive.dart';
import 'package:practae/di.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/data/datasource/mock/mock_practae_datastore.dart';
import 'package:practae/shared/domain/entities/local/practae_local_entity.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/practae_model.dart';

bool _mock = false;

/// Interface for PractaeRepository to enable dependency injection and testing.
abstract class IPractaeRepository {
  /// Get any incomplete practae for a specific learn plan (regardless of date)
  PractaeModel? getIncompletePractaeForPlan(String learnPlanId);

  /// Get the upcoming (pre-generated) practae for a specific learn plan
  PractaeModel? getUpcomingForPlan(String learnPlanId);

  /// Create a new practae
  Future<void> create(PractaeModel practae);

  /// Delete a practae by id
  Future<void> delete(String id);

  /// Delete all practae for a specific learn plan
  Future<void> deleteAllForPlan(String learnPlanId);
}

class PractaeRepository implements IPractaeRepository {
  final DatastoreBox<PractaeLocalEntity> _box;
  final AuthService _auth;

  PractaeRepository(this._box, this._auth);

  String? get userId => _auth.userId;

  List<PractaeModel> get activeActivePractae {
    final allPractae = getAll();
    return allPractae
        .where(
          (p) =>
              p.progress == PractaeProgress.inProgress || p.progress == PractaeProgress.notStarted,
        )
        .toList();
  }

  static Future<PractaeRepository> init() async {
    final datastore = gi<Datastore>();
    final mockBox = await Hive.openBox<PractaeLocalEntity>(DatastoreDataString.practae.name);
    final box = _mock
        ? MockPractaeDatastore(mockBox)
        : await datastore.openBox<PractaeLocalEntity>(DatastoreDataString.practae.name);
    return PractaeRepository(box, gi<AuthService>());
  }

  FutureOr<PractaeModel?> get(String id) {
    final entity = _box.get(id);
    return entity?.toModel();
  }

  @override
  Future<void> create(PractaeModel practae) async {
    await _box.create(practae.id, PractaeLocalEntity.fromModel(practae));
  }

  Future<void> update(PractaeModel practae) async {
    await _box.update(practae.id, PractaeLocalEntity.fromModel(practae));
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  List<PractaeModel> getAll() {
    return _box.getAll().map((e) => e.toModel()).toList();
  }

  @override
  PractaeModel? getIncompletePractaeForPlan(String learnPlanId) {
    final allPractae = getAll();

    // Find ANY practae for this plan that is not completed (past or future)
    return allPractae
        .where((p) {
          if (p.learnPlanId != learnPlanId) return false;
          final notCompleted = p.progress != PractaeProgress.completed;
          return notCompleted;
        })
        .fold<PractaeModel?>(null, (nearest, p) {
          if (nearest == null) return p;
          return p.date.isBefore(nearest.date) ? p : nearest;
        });
  }

  @override
  PractaeModel? getUpcomingForPlan(String learnPlanId) {
    final allPractae = getAll();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Find practae for this plan that is scheduled for today or future
    // and not yet completed
    return allPractae
        .where((p) {
          if (p.learnPlanId != learnPlanId) return false;
          final practaeDate = DateTime(p.date.year, p.date.month, p.date.day);
          final isNotPast = !practaeDate.isBefore(today);
          final notCompleted = p.progress != PractaeProgress.completed;
          return isNotPast && notCompleted;
        })
        .fold<PractaeModel?>(null, (nearest, p) {
          if (nearest == null) return p;
          return p.date.isBefore(nearest.date) ? p : nearest;
        });
  }

  @override
  Future<void> deleteAllForPlan(String learnPlanId) async {
    final allPractae = getAll();
    for (final practae in allPractae) {
      if (practae.learnPlanId == learnPlanId) {
        await delete(practae.id);
      }
    }
  }

  /// Get today's practae (scheduled for today)
  List<PractaeModel> getTodaysPractae() {
    final allPractae = getAll();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return allPractae.where((p) {
      final practaeDate = DateTime(p.date.year, p.date.month, p.date.day);
      return practaeDate.isAtSameMomentAs(today);
    }).toList();
  }
}

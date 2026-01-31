import 'dart:async';

import 'package:practae/di.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/domain/entities/local/learn_plan_local_entity.dart';
import 'package:practae/shared/domain/models/chat_history_model.dart';
import 'package:practae/shared/domain/models/learn_plan_model.dart';

/// Interface for LearnPlanRepository to enable dependency injection and testing.
abstract class ILearnPlanRepository {
  /// Get a learn plan by id
  FutureOr<LearnPlanModel?> get(String id);

  /// Get all learn plans
  List<LearnPlanModel> getAll();

  /// Update a learn plan
  Future<void> update(LearnPlanModel plan);
}

class LearnPlanRepository implements ILearnPlanRepository {
  final DatastoreBox<LearnPlanLocalEntity> _box;
  final AuthService _auth;

  LearnPlanRepository(this._box, this._auth);

  String? get userId => _auth.userId;

  static Future<LearnPlanRepository> init() async {
    final datastore = gi<Datastore>();
    final box = await datastore.openBox<LearnPlanLocalEntity>(DatastoreDataString.learnPlan.name);
    return LearnPlanRepository(box, gi<AuthService>());
  }

  @override
  FutureOr<LearnPlanModel?> get(String id) {
    final entity = _box.get(id);
    return entity?.toModel();
  }

  Future<void> create(LearnPlanModel plan) async {
    await _box.create(plan.id, LearnPlanLocalEntity.fromModel(plan));
  }

  @override
  Future<void> update(LearnPlanModel plan) async {
    await _box.update(plan.id, LearnPlanLocalEntity.fromModel(plan));
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  @override
  List<LearnPlanModel> getAll() {
    return _box.getAll().map((e) => e.toModel()).toList();
  }

  Future<void> addChat(String planId, ChatHistoryModel chat) async {
    final plan = await get(planId);
    if (plan != null) {
      final updatedPlan = plan.copyWith(chats: [...plan.chats, chat]);
      await update(updatedPlan);
    }
  }

  Future<void> updateStreak(String planId, int count) async {
    final plan = await get(planId);
    if (plan != null) {
      final updatedPlan = plan.copyWith(streakCount: count);
      await update(updatedPlan);
    }
  }
}

import 'dart:async';

import 'package:practae/di.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/domain/entities/local/agent_local_entity.dart';
import 'package:practae/shared/domain/models/agent_model.dart';

/// Interface for AgentRepository to enable dependency injection and testing.
abstract class IAgentRepository {
  /// Get an agent by id
  FutureOr<AgentModel?> get(String id);

  /// Get all agents
  List<AgentModel> getAll();

  /// Get all active agents
  List<AgentModel> getActive();

  /// Get all retired agents
  List<AgentModel> getRetired();

  /// Create a new agent
  Future<void> create(AgentModel agent);

  /// Update an agent
  Future<void> update(AgentModel agent);

  /// Delete an agent
  Future<void> delete(String id);
}

class AgentRepository implements IAgentRepository {
  final DatastoreBox<AgentLocalEntity> _box;
  final AuthService _auth;

  AgentRepository(this._box, this._auth);

  String? get userId => _auth.userId;

  static Future<AgentRepository> init() async {
    final datastore = gi<Datastore>();
    final box = await datastore.openBox<AgentLocalEntity>(DatastoreDataString.agent.name);
    return AgentRepository(box, gi<AuthService>());
  }

  @override
  FutureOr<AgentModel?> get(String id) {
    final entity = _box.get(id);
    return entity?.toModel();
  }

  @override
  Future<void> create(AgentModel agent) async {
    await _box.create(agent.id, AgentLocalEntity.fromModel(agent));
  }

  @override
  Future<void> update(AgentModel agent) async {
    await _box.update(agent.id, AgentLocalEntity.fromModel(agent));
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  @override
  List<AgentModel> getAll() {
    return _box.getAll().map((e) => e.toModel()).toList();
  }

  @override
  List<AgentModel> getActive() {
    return _box.getAll().where((e) => !e.isRetired).map((e) => e.toModel()).toList();
  }

  @override
  List<AgentModel> getRetired() {
    return _box.getAll().where((e) => e.isRetired).map((e) => e.toModel()).toList();
  }
}

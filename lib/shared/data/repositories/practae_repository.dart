import 'dart:async';

import 'package:hive/hive.dart';
import 'package:practae/di.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/data/datasource/mock/mock_practae_datastore.dart';
import 'package:practae/shared/domain/entities/local/practae_local_entity.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/practae_model.dart';

bool _mock = true;

class PractaeRepository {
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

  Future<void> create(PractaeModel practae) async {
    await _box.create(practae.id, PractaeLocalEntity.fromModel(practae));
  }

  Future<void> update(PractaeModel practae) async {
    await _box.update(practae.id, PractaeLocalEntity.fromModel(practae));
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  List<PractaeModel> getAll() {
    return _box.getAll().map((e) => e.toModel()).toList();
  }
}

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/goal_hive_model.dart';
import 'package:frameflow/features/sync/enums/sync_action.dart';

class GoalLocalDataSource {
  final Box<GoalHiveModel> _box;

  GoalLocalDataSource({Box<GoalHiveModel>? box})
      : _box = box ?? Hive.box<GoalHiveModel>('goals') {
    _normalizeLegacyRecords();
  }

  void _normalizeLegacyRecords() {
    for (final key in _box.keys) {
      final model = _box.get(key);
      if (model != null) {
        if (model.clientUuid.isEmpty || model.syncStatus.isEmpty) {
          final normalized = model.copyWith(
            clientUuid:
                model.clientUuid.isEmpty ? const Uuid().v4() : model.clientUuid,
            syncStatus:
                model.syncStatus.isEmpty ? 'pending' : model.syncStatus,
          );
          _box.put(key, normalized);
        }
      }
    }
  }

  List<GoalHiveModel> getGoals() {
    return _box.values.where((g) => !g.isDeleted).toList();
  }

  List<GoalHiveModel> getAllRawGoals() {
    return _box.values.toList();
  }

  GoalHiveModel? getGoalById(int id) {
    try {
      return _box.values.firstWhere((g) => g.id == id && !g.isDeleted);
    } catch (_) {
      return null;
    }
  }

  GoalHiveModel? getGoalByClientUuid(String clientUuid) {
    try {
      return _box.values.firstWhere((g) => g.clientUuid == clientUuid);
    } catch (_) {
      return null;
    }
  }

  GoalHiveModel? getGoalByServerId(int serverId) {
    try {
      return _box.values.firstWhere((g) => g.serverId == serverId);
    } catch (_) {
      return null;
    }
  }

  int generateId() {
    return _generateId();
  }

  Future<void> updateGoalModel(GoalHiveModel model) async {
    await _box.put(model.id, model);
  }

  Future<GoalHiveModel> createGoal({
    required String title,
    String? description,
    required String color,
  }) async {
    final newId = _generateId();
    final model = GoalHiveModel(
      id: newId,
      title: title,
      description: description ?? '',
      isCompleted: false,
      color: color,
      clientUuid: const Uuid().v4(),
      syncStatus: 'pending',
      isDeleted: false,
      syncAction: SyncAction.create,
    );
    await _box.put(newId, model);
    return model;
  }

  Future<GoalHiveModel> updateGoal(
    int id, {
    String? title,
    String? description,
  }) async {
    final existing = getGoalById(id);
    if (existing == null) {
      throw Exception('Goal with id $id not found');
    }
    final nextAction =
        (existing.serverId == null || existing.syncAction == SyncAction.create)
            ? SyncAction.create
            : SyncAction.update;

    final updated = existing.copyWith(
      title: title ?? existing.title,
      description: description ?? existing.description,
      syncAction: nextAction,
      syncStatus: 'pending',
    );
    await _box.put(id, updated);
    return updated;
  }

  Future<void> deleteGoal(int id) async {
    final existing = getGoalById(id);
    if (existing == null) return;

    if (existing.serverId == null || existing.syncAction == SyncAction.create) {
      await _box.delete(id);
    } else {
      final updated = existing.copyWith(
        isDeleted: true,
        deletedAt: DateTime.now(),
        syncAction: SyncAction.delete,
        syncStatus: 'pending',
      );
      await _box.put(id, updated);
    }
  }

  Future<void> hardDeleteGoal(int id) async {
    await _box.delete(id);
  }

  Future<GoalHiveModel> toggleGoalCompletion(int id) async {
    final existing = getGoalById(id);
    if (existing == null) {
      throw Exception('Goal with id $id not found');
    }
    final nextAction =
        (existing.serverId == null || existing.syncAction == SyncAction.create)
            ? SyncAction.create
            : SyncAction.update;

    final updated = existing.copyWith(
      isCompleted: !existing.isCompleted,
      syncAction: nextAction,
      syncStatus: 'pending',
    );
    await _box.put(id, updated);
    return updated;
  }

  int _generateId() {
    if (_box.isEmpty) return 1;
    final maxId = _box.values.map((g) => g.id).reduce((a, b) => a > b ? a : b);
    return maxId + 1;
  }
}


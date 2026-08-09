import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/subtask_hive_model.dart';
import 'package:frameflow/features/sync/enums/sync_action.dart';

class SubtaskLocalDataSource {
  final Box<SubtaskHiveModel> _box;

  SubtaskLocalDataSource({Box<SubtaskHiveModel>? box})
      : _box = box ?? Hive.box<SubtaskHiveModel>('subtasks');

  List<SubtaskHiveModel> getSubtasksForTask(int taskId) {
    return _box.values.where((s) => s.taskId == taskId && !s.isDeleted).toList();
  }

  List<SubtaskHiveModel> getSubtasksForTaskByClientUuid(String taskClientUuid) {
    return _box.values
        .where((s) => s.taskClientUuid == taskClientUuid && !s.isDeleted)
        .toList();
  }

  List<SubtaskHiveModel> getAllRawSubtasks() {
    return _box.values.toList();
  }

  SubtaskHiveModel? getSubtaskById(int id) {
    try {
      return _box.get(id);
    } catch (_) {
      return null;
    }
  }

  SubtaskHiveModel? getSubtaskByClientUuid(String clientUuid) {
    try {
      return _box.values.firstWhere((s) => s.clientUuid == clientUuid);
    } catch (_) {
      return null;
    }
  }

  SubtaskHiveModel? getSubtaskByServerId(int serverId) {
    try {
      return _box.values.firstWhere((s) => s.serverId == serverId);
    } catch (_) {
      return null;
    }
  }

  int generateId() {
    int maxId = 0;
    for (final key in _box.keys) {
      if (key is int && key > maxId) {
        maxId = key;
      }
    }
    return maxId + 1;
  }

  Future<SubtaskHiveModel> addSubtask({
    required int taskId,
    required String title,
    String? taskClientUuid,
  }) async {
    final id = generateId();
    final model = SubtaskHiveModel(
      id: id,
      title: title,
      isCompleted: false,
      taskId: taskId,
      taskClientUuid: taskClientUuid,
      clientUuid: const Uuid().v4(),
      syncStatus: 'pending',
      syncAction: SyncAction.create,
    );
    await _box.put(id, model);
    return model;
  }

  Future<void> updateSubtaskModel(SubtaskHiveModel model) async {
    await _box.put(model.id, model);
  }

  Future<SubtaskHiveModel> toggleSubtaskCompletion(int id) async {
    final existing = getSubtaskById(id);
    if (existing == null) {
      throw Exception('Subtask with id $id not found');
    }

    final newIsCompleted = !existing.isCompleted;
    final nextAction =
        (existing.serverId == null || existing.syncAction == SyncAction.create)
            ? SyncAction.create
            : SyncAction.update;

    final updated = existing.copyWith(
      isCompleted: newIsCompleted,
      syncAction: nextAction,
      syncStatus: 'pending',
    );

    await _box.put(id, updated);
    return updated;
  }

  Future<void> deleteSubtask(int id) async {
    final existing = getSubtaskById(id);
    if (existing == null) return;

    if (existing.serverId == null) {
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

  Future<void> hardDeleteSubtask(int id) async {
    await _box.delete(id);
  }

  Future<void> deleteSubtasksForTask(int taskId) async {
    final subtasks = _box.values.where((s) => s.taskId == taskId).toList();
    for (final subtask in subtasks) {
      await deleteSubtask(subtask.id);
    }
  }

  Future<void> resetSubtasksForTask(int taskId) async {
    final subtasks = _box.values.where((s) => s.taskId == taskId && !s.isDeleted).toList();
    for (final subtask in subtasks) {
      if (subtask.isCompleted) {
        final nextAction =
            (subtask.serverId == null || subtask.syncAction == SyncAction.create)
                ? SyncAction.create
                : SyncAction.update;
        final updated = subtask.copyWith(
          isCompleted: false,
          syncAction: nextAction,
          syncStatus: 'pending',
        );
        await _box.put(subtask.id, updated);
      }
    }
  }
}

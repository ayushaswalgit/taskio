import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../domain/utils/recurrence_helper.dart';
import '../models/task_hive_model.dart';
import 'subtask_local_data_source.dart';
import 'package:frameflow/features/sync/enums/sync_action.dart';

class TaskLocalDataSource {
  final Box<TaskHiveModel> _box;
  final SubtaskLocalDataSource? _subtaskLocal;

  TaskLocalDataSource({
    Box<TaskHiveModel>? box,
    SubtaskLocalDataSource? subtaskLocal,
  })  : _box = box ?? Hive.box<TaskHiveModel>('tasks'),
        _subtaskLocal = subtaskLocal ?? SubtaskLocalDataSource() {
    _normalizeLegacyRecords();
  }

  void _normalizeLegacyRecords() {
    for (final key in _box.keys) {
      final model = _box.get(key);
      if (model != null) {
        bool needsUpdate = false;
        var updated = model;
        if (model.clientUuid.isEmpty || model.syncStatus.isEmpty) {
          updated = updated.copyWith(
            clientUuid:
                model.clientUuid.isEmpty ? const Uuid().v4() : model.clientUuid,
            syncStatus:
                model.syncStatus.isEmpty ? 'pending' : model.syncStatus,
          );
          needsUpdate = true;
        }
        if (model.notificationId == null) {
          updated = updated.copyWith(
            notificationId: model.id,
          );
          needsUpdate = true;
        }
        if (model.recurrenceType.isEmpty) {
          updated = updated.copyWith(
            recurrenceType: 'none',
          );
          needsUpdate = true;
        }
        if (needsUpdate) {
          _box.put(key, updated);
        }
      }
    }
  }

  List<TaskHiveModel> getTasks() {
    return _box.values.where((t) => !t.isDeleted).toList();
  }

  List<TaskHiveModel> getAllRawTasks() {
    return _box.values.toList();
  }

  List<TaskHiveModel> getTasksByGoalId(int goalId) {
    return _box.values.where((t) => t.goalId == goalId && !t.isDeleted).toList();
  }

  TaskHiveModel? getTaskById(int id) {
    try {
      return _box.values.firstWhere((t) => t.id == id && !t.isDeleted);
    } catch (_) {
      return null;
    }
  }

  TaskHiveModel? getTaskByClientUuid(String clientUuid) {
    try {
      return _box.values.firstWhere((t) => t.clientUuid == clientUuid);
    } catch (_) {
      return null;
    }
  }

  TaskHiveModel? getTaskByServerId(int serverId) {
    try {
      return _box.values.firstWhere((t) => t.serverId == serverId);
    } catch (_) {
      return null;
    }
  }

  int generateId() {
    return _generateId();
  }

  Future<void> updateTaskModel(TaskHiveModel model) async {
    await _box.put(model.id, model);
  }

  Future<TaskHiveModel> createTask({
    required String title,
    String? description,
    int? goalId,
    required int priorityId,
    DateTime? dueDate,
    String? recurrenceType,
  }) async {
    final newId = _generateId();
    final model = TaskHiveModel(
      id: newId,
      title: title,
      description: description ?? '',
      goalId: goalId,
      isCompleted: false,
      priorityId: priorityId,
      statusId: 1,
      dueDate: dueDate,
      recurrenceType: recurrenceType ?? 'none',
      clientUuid: const Uuid().v4(),
      syncStatus: 'pending',
      isDeleted: false,
      syncAction: SyncAction.create,
    );
    await _box.put(newId, model);
    return model;
  }

  Future<TaskHiveModel> updateTask(
    int id, {
    String? title,
    String? description,
    int? goalId,
    Object? dueDate = _undefined,
    String? recurrenceType,
  }) async {
    final existing = getTaskById(id);
    if (existing == null) {
      throw Exception('Task with id $id not found');
    }
    final nextAction =
        (existing.serverId == null || existing.syncAction == SyncAction.create)
            ? SyncAction.create
            : SyncAction.update;

    final updated = existing.copyWith(
      title: title ?? existing.title,
      description: description ?? existing.description,
      goalId: goalId ?? existing.goalId,
      dueDate: dueDate == _undefined ? existing.dueDate : dueDate as DateTime?,
      recurrenceType: recurrenceType ?? existing.recurrenceType,
      syncAction: nextAction,
      syncStatus: 'pending',
    );
    await _box.put(id, updated);
    return updated;
  }

  static const _undefined = Object();

  Future<void> deleteTask(int id) async {
    final existing = getTaskById(id);
    if (existing == null) return;

    await _subtaskLocal?.deleteSubtasksForTask(id);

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

  Future<void> hardDeleteTask(int id) async {
    await _subtaskLocal?.deleteSubtasksForTask(id);
    await _box.delete(id);
  }

  Future<TaskHiveModel> toggleTaskCompletion(int id) async {
    final existing = getTaskById(id);
    if (existing == null) {
      throw Exception('Task with id $id not found');
    }

    final isRecurring = existing.recurrenceType != 'none' && existing.recurrenceType.isNotEmpty;

    // Recurring task completion rule:
    // 1. Calculate next due date
    // 2. Update the SAME task record
    // 3. Reset isCompleted = false
    // 4. Keep same id, serverId, clientUuid, notificationId
    // 5. Reset subtasks isCompleted = false
    if (!existing.isCompleted && isRecurring) {
      final baseDate = existing.dueDate ?? DateTime.now();
      final nextDueDate = RecurrenceHelper.calculateNextDueDate(baseDate, existing.recurrenceType);

      final nextAction =
          (existing.serverId == null || existing.syncAction == SyncAction.create)
              ? SyncAction.create
              : SyncAction.update;

      final updated = existing.copyWith(
        dueDate: nextDueDate,
        isCompleted: false,
        statusId: 1,
        syncAction: nextAction,
        syncStatus: 'pending',
      );

      await _box.put(id, updated);
      await _subtaskLocal?.resetSubtasksForTask(id);
      return updated;
    }

    // Normal completion toggle
    final newIsCompleted = !existing.isCompleted;
    final nextAction =
        (existing.serverId == null || existing.syncAction == SyncAction.create)
            ? SyncAction.create
            : SyncAction.update;

    final updated = existing.copyWith(
      isCompleted: newIsCompleted,
      statusId: newIsCompleted ? 3 : 1,
      syncAction: nextAction,
      syncStatus: 'pending',
    );
    await _box.put(id, updated);
    return updated;
  }

  int _generateId() {
    if (_box.isEmpty) return 1;
    final maxId = _box.values.map((t) => t.id).reduce((a, b) => a > b ? a : b);
    return maxId + 1;
  }
}

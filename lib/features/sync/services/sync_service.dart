import 'package:flutter/foundation.dart';

import '../../goal/data/datasource/goal_local_data_source.dart';
import '../../goal/data/datasource/goal_remote_data_source.dart';
import '../../task/data/datasource/task_local_data_source.dart';
import '../../task/data/datasource/task_remote_data_source.dart';
import 'package:frameflow/features/sync/enums/sync_action.dart';

class SyncService {
  final GoalLocalDataSource _goalLocal;
  final TaskLocalDataSource _taskLocal;
  final GoalRemoteDataSource _goalRemote;
  final TaskRemoteDataSource _taskRemote;

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  SyncService({
    required GoalLocalDataSource goalLocal,
    required TaskLocalDataSource taskLocal,
    required GoalRemoteDataSource goalRemote,
    required TaskRemoteDataSource taskRemote,
  })  : _goalLocal = goalLocal,
        _taskLocal = taskLocal,
        _goalRemote = goalRemote,
        _taskRemote = taskRemote;

  Future<void> performSynchronization() async {
    if (_isSyncing) {
      if (kDebugMode) {
        print('[SYNC] Synchronization already in progress. Skipping.');
      }
      return;
    }

    _isSyncing = true;
    if (kDebugMode) {
      print('[SYNC] Starting guest -> authenticated synchronization...');
    }

    try {
      // Step 1: Create Goals
      final goalIdMap = await syncCreatedGoals();

      // Step 2: Create Tasks
      await syncCreatedTasks(goalIdMap);

      // Step 3: Update Goals
      await syncUpdatedGoals();

      // Step 4: Update Tasks
      await syncUpdatedTasks(goalIdMap);

      // Step 5: Delete Tasks
      await syncDeletedTasks();

      // Step 6: Delete Goals
      await syncDeletedGoals();

      if (kDebugMode) {
        print('[SYNC] Full synchronization flow completed successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[SYNC] Error during synchronization: $e');
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<Map<int, int>> syncCreatedGoals() async {
    final Map<int, int> goalIdMap = {};
    final rawGoals = _goalLocal.getAllRawGoals();

    for (final g in rawGoals) {
      if (g.serverId != null) {
        goalIdMap[g.id] = g.serverId!;
      }
    }

    final createdGoals = rawGoals
        .where((g) =>
            !g.isDeleted &&
            g.serverId == null &&
            (g.syncAction == SyncAction.create || g.syncStatus != 'synced'))
        .toList();

    if (kDebugMode) {
      print('[SYNC] Found ${createdGoals.length} pending Goal creation(s).');
    }

    for (final goal in createdGoals) {
      try {
        if (kDebugMode) {
          print(
            '[SYNC] Creating Goal: "${goal.title}" (local id: ${goal.id}, clientUuid: ${goal.clientUuid})...',
          );
        }

        final response = await _goalRemote.createGoal(
          title: goal.title,
          description: goal.description,
          color: goal.color ?? '#4CAF50',
          clientUuid: goal.clientUuid,
        );

        final serverId = response['id'] as int?;
        if (serverId != null) {
          if (kDebugMode) {
            print('[SYNC] Goal Created -> serverId=$serverId');
          }
          goalIdMap[goal.id] = serverId;
          final updated = goal.copyWith(
            serverId: serverId,
            syncStatus: 'synced',
            syncAction: SyncAction.none,
          );
          await _goalLocal.updateGoalModel(updated);
        }
      } catch (e) {
        if (kDebugMode) {
          print('[SYNC] Failed to create Goal "${goal.title}": $e');
        }
        final failedGoal = goal.copyWith(syncStatus: 'failed');
        await _goalLocal.updateGoalModel(failedGoal);
      }
    }

    return goalIdMap;
  }

  Future<void> syncCreatedTasks(Map<int, int> goalIdMap) async {
    final rawTasks = _taskLocal.getAllRawTasks();
    final createdTasks = rawTasks
        .where((t) =>
            !t.isDeleted &&
            t.serverId == null &&
            (t.syncAction == SyncAction.create || t.syncStatus != 'synced'))
        .toList();

    if (kDebugMode) {
      print('[SYNC] Found ${createdTasks.length} pending Task creation(s).');
    }

    for (final task in createdTasks) {
      try {
        int? serverGoalId;
        if (task.goalId != null) {
          serverGoalId = goalIdMap[task.goalId];
          if (serverGoalId == null) {
            final localGoal = _goalLocal.getGoalById(task.goalId!);
            serverGoalId = localGoal?.serverId;
          }
        }

        if (kDebugMode) {
          print(
            '[SYNC] Creating Task: "${task.title}" (local id: ${task.id}, clientUuid: ${task.clientUuid})...',
          );
        }

        final response = await _taskRemote.createTask(
          title: task.title,
          description: task.description,
          goalId: serverGoalId,
          priorityId: task.priorityId ?? 2,
          clientUuid: task.clientUuid,
        );

        final serverId = response['id'] as int?;
        if (serverId != null) {
          if (kDebugMode) {
            print('[SYNC] Task Created -> serverId=$serverId');
          }
          final updated = task.copyWith(
            serverId: serverId,
            syncStatus: 'synced',
            syncAction: SyncAction.none,
          );
          await _taskLocal.updateTaskModel(updated);
        }
      } catch (e) {
        if (kDebugMode) {
          print('[SYNC] Failed to create Task "${task.title}": $e');
        }
        final failedTask = task.copyWith(syncStatus: 'failed');
        await _taskLocal.updateTaskModel(failedTask);
      }
    }
  }

  Future<void> syncUpdatedGoals() async {
    final rawGoals = _goalLocal.getAllRawGoals();
    final updatedGoals = rawGoals
        .where((g) =>
            !g.isDeleted &&
            g.serverId != null &&
            (g.syncAction == SyncAction.update || g.syncStatus == 'failed'))
        .toList();

    if (kDebugMode) {
      print('[SYNC] Found ${updatedGoals.length} pending Goal update(s).');
    }

    for (final goal in updatedGoals) {
      try {
        if (kDebugMode) {
          print(
            '[SYNC] Updating Goal: "${goal.title}" (serverId: ${goal.serverId})...',
          );
        }

        await _goalRemote.updateGoal(
          goal.serverId!,
          title: goal.title,
          description: goal.description,
          color: goal.color,
        );

        if (kDebugMode) {
          print('[SYNC] Updating Goal -> PATCH Success -> Goal Synced');
        }

        final updated = goal.copyWith(
          syncStatus: 'synced',
          syncAction: SyncAction.none,
        );
        await _goalLocal.updateGoalModel(updated);
      } catch (e) {
        if (kDebugMode) {
          print('[SYNC] Failed to update Goal "${goal.title}": $e');
        }
        final failedGoal = goal.copyWith(syncStatus: 'failed');
        await _goalLocal.updateGoalModel(failedGoal);
      }
    }
  }

  Future<void> syncUpdatedTasks(Map<int, int> goalIdMap) async {
    final rawTasks = _taskLocal.getAllRawTasks();
    final updatedTasks = rawTasks
        .where((t) =>
            !t.isDeleted &&
            t.serverId != null &&
            (t.syncAction == SyncAction.update || t.syncStatus == 'failed'))
        .toList();

    if (kDebugMode) {
      print('[SYNC] Found ${updatedTasks.length} pending Task update(s).');
    }

    for (final task in updatedTasks) {
      try {
        int? serverGoalId;
        if (task.goalId != null) {
          serverGoalId = goalIdMap[task.goalId];
          if (serverGoalId == null) {
            final localGoal = _goalLocal.getGoalById(task.goalId!);
            serverGoalId = localGoal?.serverId;
          }
        }

        if (kDebugMode) {
          print(
            '[SYNC] Updating Task: "${task.title}" (serverId: ${task.serverId})...',
          );
        }

        await _taskRemote.updateTask(
          task.serverId!,
          title: task.title,
          description: task.description,
          goalId: serverGoalId,
          priorityId: task.priorityId,
        );

        if (kDebugMode) {
          print('[SYNC] Updating Task -> PATCH Success -> Task Synced');
        }

        final updated = task.copyWith(
          syncStatus: 'synced',
          syncAction: SyncAction.none,
        );
        await _taskLocal.updateTaskModel(updated);
      } catch (e) {
        if (kDebugMode) {
          print('[SYNC] Failed to update Task "${task.title}": $e');
        }
        final failedTask = task.copyWith(syncStatus: 'failed');
        await _taskLocal.updateTaskModel(failedTask);
      }
    }
  }

  Future<void> syncDeletedTasks() async {
    final rawTasks = _taskLocal.getAllRawTasks();
    final deletedTasks = rawTasks.where((t) => t.isDeleted).toList();

    if (kDebugMode) {
      print('[SYNC] Found ${deletedTasks.length} pending Task deletion(s).');
    }

    for (final task in deletedTasks) {
      if (task.serverId == null) {
        await _taskLocal.hardDeleteTask(task.id);
        continue;
      }

      try {
        if (kDebugMode) {
          print(
            '[SYNC] Deleting Task: "${task.title}" (serverId: ${task.serverId})...',
          );
        }

        await _taskRemote.deleteTask(task.serverId!);

        if (kDebugMode) {
          print('[SYNC] Deleting Task -> DELETE Success -> Removed from Hive');
        }

        await _taskLocal.hardDeleteTask(task.id);
      } catch (e) {
        if (kDebugMode) {
          print('[SYNC] Failed to delete Task "${task.title}": $e');
        }
        final failedTask = task.copyWith(
          syncStatus: 'failed',
          syncAction: SyncAction.delete,
        );
        await _taskLocal.updateTaskModel(failedTask);
      }
    }
  }

  Future<void> syncDeletedGoals() async {
    final rawGoals = _goalLocal.getAllRawGoals();
    final deletedGoals = rawGoals.where((g) => g.isDeleted).toList();

    if (kDebugMode) {
      print('[SYNC] Found ${deletedGoals.length} pending Goal deletion(s).');
    }

    for (final goal in deletedGoals) {
      if (goal.serverId == null) {
        await _goalLocal.hardDeleteGoal(goal.id);
        continue;
      }

      try {
        if (kDebugMode) {
          print(
            '[SYNC] Deleting Goal: "${goal.title}" (serverId: ${goal.serverId})...',
          );
        }

        await _goalRemote.deleteGoal(goal.serverId!);

        if (kDebugMode) {
          print('[SYNC] Deleting Goal -> DELETE Success -> Removed from Hive');
        }

        await _goalLocal.hardDeleteGoal(goal.id);
      } catch (e) {
        if (kDebugMode) {
          print('[SYNC] Failed to delete Goal "${goal.title}": $e');
        }
        final failedGoal = goal.copyWith(
          syncStatus: 'failed',
          syncAction: SyncAction.delete,
        );
        await _goalLocal.updateGoalModel(failedGoal);
      }
    }
  }
}

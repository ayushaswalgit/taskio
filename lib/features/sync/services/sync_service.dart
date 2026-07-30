import 'package:flutter/foundation.dart';

import '../../goal/data/datasource/goal_local_data_source.dart';
import '../../goal/data/datasource/goal_remote_data_source.dart';
import '../../task/data/datasource/task_local_data_source.dart';
import '../../task/data/datasource/task_remote_data_source.dart';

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
      final goalIdMap = await syncGoals();
      await syncTasks(goalIdMap);
      if (kDebugMode) {
        print('[SYNC] Synchronization completed successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[SYNC] Error during synchronization: $e');
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<Map<int, int>> syncGoals() async {
    final Map<int, int> goalIdMap = {};
    final localGoals = _goalLocal.getGoals();

    // Populate mapping for already synced goals
    for (final goal in localGoals) {
      if (goal.serverId != null) {
        goalIdMap[goal.id] = goal.serverId!;
      }
    }

    final unsyncedGoals =
        localGoals.where((g) => g.serverId == null || !g.isSynced).toList();

    if (kDebugMode) {
      print('[SYNC] Found ${unsyncedGoals.length} unsynced Goal(s).');
    }

    for (final goal in unsyncedGoals) {
      try {
        if (kDebugMode) {
          print(
            '[SYNC] Uploading Goal: "${goal.title}" (local id: ${goal.id}, clientUuid: ${goal.clientUuid})...',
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
            print(
              '[SYNC] Goal "${goal.title}" -> Created/Retrieved serverId=$serverId',
            );
          }
          goalIdMap[goal.id] = serverId;
          final updated = goal.copyWith(
            serverId: serverId,
            syncStatus: 'synced',
          );
          await _goalLocal.updateGoalModel(updated);
        }
      } catch (e) {
        if (kDebugMode) {
          print(
            '[SYNC] Failed to upload Goal "${goal.title}" (local id: ${goal.id}): $e',
          );
        }
        final failedGoal = goal.copyWith(syncStatus: 'failed');
        await _goalLocal.updateGoalModel(failedGoal);
      }
    }

    return goalIdMap;
  }

  Future<void> syncTasks(Map<int, int> goalIdMap) async {
    final localTasks = _taskLocal.getTasks();
    final unsyncedTasks =
        localTasks.where((t) => t.serverId == null || !t.isSynced).toList();

    if (kDebugMode) {
      print('[SYNC] Found ${unsyncedTasks.length} unsynced Task(s).');
    }

    for (final task in unsyncedTasks) {
      try {
        int? serverGoalId;
        if (task.goalId != null) {
          serverGoalId = goalIdMap[task.goalId];
          if (serverGoalId == null) {
            final localGoal = _goalLocal.getGoalById(task.goalId!);
            serverGoalId = localGoal?.serverId;
          }
          if (kDebugMode) {
            print(
              '[SYNC] Mapped Task "${task.title}" Goal local ID ${task.goalId} -> Server Goal ID $serverGoalId',
            );
          }
        }

        if (kDebugMode) {
          print(
            '[SYNC] Uploading Task: "${task.title}" (local id: ${task.id}, clientUuid: ${task.clientUuid})...',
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
            print(
              '[SYNC] Task "${task.title}" -> Created/Retrieved serverId=$serverId',
            );
          }
          final updated = task.copyWith(
            serverId: serverId,
            syncStatus: 'synced',
          );
          await _taskLocal.updateTaskModel(updated);
        }
      } catch (e) {
        if (kDebugMode) {
          print(
            '[SYNC] Failed to upload Task "${task.title}" (local id: ${task.id}): $e',
          );
        }
        final failedTask = task.copyWith(syncStatus: 'failed');
        await _taskLocal.updateTaskModel(failedTask);
      }
    }
  }
}

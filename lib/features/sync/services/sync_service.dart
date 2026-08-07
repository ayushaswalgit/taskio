import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../../../core/services/notification_service.dart';
import '../../goal/data/datasource/goal_local_data_source.dart';
import '../../goal/data/datasource/goal_remote_data_source.dart';
import '../../task/data/datasource/task_local_data_source.dart';
import '../../task/data/datasource/task_remote_data_source.dart';
import 'package:frameflow/features/sync/enums/sync_action.dart';
import '../../goal/data/models/goal_hive_model.dart';
import '../../task/data/models/task_hive_model.dart';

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

      // Step 7: Download and Merge Goals from Server
      final serverGoalIdToLocalIdMap = await downloadAndMergeGoals();

      // Step 8: Download and Merge Tasks from Server
      await downloadAndMergeTasks(serverGoalIdToLocalIdMap);

      // Reschedule all valid local task notifications after synchronization
      if (Hive.isBoxOpen('tasks')) {
        await NotificationService.instance.rescheduleAllTasksFromHive(
          Hive.box<TaskHiveModel>('tasks'),
        );
      }

      if (kDebugMode) {
        print('[SYNC] Full synchronization flow completed successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[SYNC] Error during synchronization: $e');
      }
      rethrow;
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
          dueDate: task.dueDate,
          recurrenceType: task.recurrenceType,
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
          dueDate: task.dueDate,
          recurrenceType: task.recurrenceType,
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

  Future<Map<int, int>> downloadAndMergeGoals() async {
    final Map<int, int> serverGoalIdToLocalIdMap = {};

    if (kDebugMode) {
      print('[SYNC] Fetching Goals from server for download & merge...');
    }

    try {
      final remoteGoals = await _goalRemote.getGoals();
      if (kDebugMode) {
        print('[SYNC] Received ${remoteGoals.length} Goal(s) from server.');
      }

      final Set<int> remoteServerIds = {};

      for (final remoteGoal in remoteGoals) {
        final int serverId = remoteGoal['id'] as int;
        remoteServerIds.add(serverId);

        final String title = remoteGoal['title'] as String? ?? '';
        final String description = remoteGoal['description'] as String? ?? '';
        final String? color = remoteGoal['color'] as String?;
        final String? clientUuid = remoteGoal['clientUuid'] as String?;
        final bool isCompleted = remoteGoal['isCompleted'] as bool? ??
            (remoteGoal['progress'] == 100);

        GoalHiveModel? localGoal;

        if (clientUuid != null && clientUuid.isNotEmpty) {
          localGoal = _goalLocal.getGoalByClientUuid(clientUuid);
        }

        localGoal ??= _goalLocal.getGoalByServerId(serverId);

        if (localGoal != null) {
          serverGoalIdToLocalIdMap[serverId] = localGoal.id;

          // Conflict check: Local wins if pending or has un-synced action
          if (localGoal.syncStatus == 'pending' ||
              localGoal.syncAction != SyncAction.none) {
            if (kDebugMode) {
              print(
                  '[SYNC] Local Goal "${localGoal.title}" has pending changes. Preserving local version.');
            }
            if (localGoal.serverId == null) {
              final updatedWithServerId = localGoal.copyWith(serverId: serverId);
              await _goalLocal.updateGoalModel(updatedWithServerId);
            }
          } else {
            if (kDebugMode) {
              print(
                  '[SYNC] Overwriting local Goal "${localGoal.title}" (id: ${localGoal.id}) with server data.');
            }
            final updatedGoal = localGoal.copyWith(
              title: title,
              description: description,
              color: color,
              isCompleted: isCompleted,
              serverId: serverId,
              clientUuid: (clientUuid != null && clientUuid.isNotEmpty)
                  ? clientUuid
                  : localGoal.clientUuid,
              syncStatus: 'synced',
              syncAction: SyncAction.none,
              isDeleted: false,
            );
            await _goalLocal.updateGoalModel(updatedGoal);
          }
        } else {
          // ClientUuid does not exist locally -> Insert into Hive
          final newId = _goalLocal.generateId();
          serverGoalIdToLocalIdMap[serverId] = newId;

          if (kDebugMode) {
            print(
                '[SYNC] Inserting new remote Goal "$title" (serverId: $serverId) into local Hive as id $newId...');
          }

          final newGoal = GoalHiveModel(
            id: newId,
            title: title,
            description: description,
            isCompleted: isCompleted,
            color: color,
            serverId: serverId,
            clientUuid: clientUuid,
            syncStatus: 'synced',
            syncAction: SyncAction.none,
            isDeleted: false,
          );
          await _goalLocal.updateGoalModel(newGoal);
        }
      }

      // Cleanup step (Additional Requirement):
      // Remove synced local goals whose serverId is NOT present in the server response.
      final allLocalGoals = _goalLocal.getAllRawGoals();
      for (final localGoal in allLocalGoals) {
        if (localGoal.serverId != null &&
            !remoteServerIds.contains(localGoal.serverId) &&
            localGoal.syncStatus == 'synced' &&
            localGoal.syncAction == SyncAction.none) {
          if (kDebugMode) {
            print(
                '[SYNC] Goal "${localGoal.title}" (serverId: ${localGoal.serverId}) was deleted on server. Hard deleting locally.');
          }
          await _goalLocal.hardDeleteGoal(localGoal.id);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('[SYNC] Error during Goals download & merge: $e');
      }
      rethrow;
    }

    return serverGoalIdToLocalIdMap;
  }

  Future<void> downloadAndMergeTasks(
      Map<int, int> serverGoalIdToLocalIdMap) async {
    if (kDebugMode) {
      print('[SYNC] Fetching Tasks from server for download & merge...');
    }

    try {
      final remoteTasks = await _taskRemote.getTasks();
      if (kDebugMode) {
        print('[SYNC] Received ${remoteTasks.length} Task(s) from server.');
      }

      final Set<int> remoteServerIds = {};

      for (final remoteTask in remoteTasks) {
        final int serverId = remoteTask['id'] as int;
        remoteServerIds.add(serverId);

        final String title = remoteTask['title'] as String? ?? '';
        final String description = remoteTask['description'] as String? ?? '';
        final String? clientUuid = remoteTask['clientUuid'] as String?;
        final int? serverGoalId = remoteTask['goalId'] as int?;
        final int priorityId = remoteTask['priorityId'] as int? ?? 2;
        final int statusId = remoteTask['taskStatusId'] as int? ?? 1;
        final bool isCompleted = statusId == 3;
        final DateTime? dueDate = remoteTask['dueDate'] != null
            ? DateTime.tryParse(remoteTask['dueDate'].toString())
            : null;
        final String recurrenceType =
            (remoteTask['recurrenceType'] ?? remoteTask['recurrence_type'] ?? 'none').toString();

        // Map remote goalId to local Goal Hive model ID
        int? localGoalId;
        if (serverGoalId != null) {
          localGoalId = serverGoalIdToLocalIdMap[serverGoalId];
          if (localGoalId == null) {
            final localGoal = _goalLocal.getGoalByServerId(serverGoalId);
            localGoalId = localGoal?.id;
          }
        }

        TaskHiveModel? localTask;

        if (clientUuid != null && clientUuid.isNotEmpty) {
          localTask = _taskLocal.getTaskByClientUuid(clientUuid);
        }

        localTask ??= _taskLocal.getTaskByServerId(serverId);

        if (localTask != null) {
          // Conflict check: Local wins if pending or has un-synced action
          if (localTask.syncStatus == 'pending' ||
              localTask.syncAction != SyncAction.none) {
            if (kDebugMode) {
              print(
                  '[SYNC] Local Task "${localTask.title}" has pending changes. Preserving local version.');
            }
            if (localTask.serverId == null) {
              final updatedWithServerId = localTask.copyWith(serverId: serverId);
              await _taskLocal.updateTaskModel(updatedWithServerId);
            }
          } else {
            if (kDebugMode) {
              print(
                  '[SYNC] Overwriting local Task "${localTask.title}" (id: ${localTask.id}) with server data.');
            }
            final updatedTask = localTask.copyWith(
              title: title,
              description: description,
              goalId: localGoalId ?? localTask.goalId,
              isCompleted: isCompleted,
              priorityId: priorityId,
              statusId: statusId,
              dueDate: dueDate,
              recurrenceType: recurrenceType,
              serverId: serverId,
              clientUuid: (clientUuid != null && clientUuid.isNotEmpty)
                  ? clientUuid
                  : localTask.clientUuid,
              syncStatus: 'synced',
              syncAction: SyncAction.none,
              isDeleted: false,
            );
            await _taskLocal.updateTaskModel(updatedTask);
          }
        } else {
          // ClientUuid does not exist locally -> Insert into Hive
          final newId = _taskLocal.generateId();

          if (kDebugMode) {
            print(
                '[SYNC] Inserting new remote Task "$title" (serverId: $serverId) into local Hive as id $newId...');
          }

          final newTask = TaskHiveModel(
            id: newId,
            title: title,
            description: description,
            goalId: localGoalId,
            isCompleted: isCompleted,
            priorityId: priorityId,
            statusId: statusId,
            dueDate: dueDate,
            recurrenceType: recurrenceType,
            serverId: serverId,
            clientUuid: clientUuid,
            syncStatus: 'synced',
            syncAction: SyncAction.none,
            isDeleted: false,
          );
          await _taskLocal.updateTaskModel(newTask);
        }
      }

      // Cleanup step (Additional Requirement):
      // Remove synced local tasks whose serverId is NOT present in the server response.
      final allLocalTasks = _taskLocal.getAllRawTasks();
      for (final localTask in allLocalTasks) {
        if (localTask.serverId != null &&
            !remoteServerIds.contains(localTask.serverId) &&
            localTask.syncStatus == 'synced' &&
            localTask.syncAction == SyncAction.none) {
          if (kDebugMode) {
            print(
                '[SYNC] Task "${localTask.title}" (serverId: ${localTask.serverId}) was deleted on server. Hard deleting locally.');
          }
          await _taskLocal.hardDeleteTask(localTask.id);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('[SYNC] Error during Tasks download & merge: $e');
      }
      rethrow;
    }
  }
}

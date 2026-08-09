import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../../../core/services/notification_service.dart';
import '../../goal/data/datasource/goal_local_data_source.dart';
import '../../goal/data/datasource/goal_remote_data_source.dart';
import '../../task/data/datasource/subtask_local_data_source.dart';
import '../../task/data/datasource/subtask_remote_data_source.dart';
import '../../task/data/datasource/task_local_data_source.dart';
import '../../task/data/datasource/task_remote_data_source.dart';
import 'package:frameflow/features/sync/enums/sync_action.dart';
import '../../goal/data/models/goal_hive_model.dart';
import '../../task/data/models/subtask_hive_model.dart';
import '../../task/data/models/task_hive_model.dart';

class SyncService {
  final GoalLocalDataSource _goalLocal;
  final TaskLocalDataSource _taskLocal;
  final SubtaskLocalDataSource _subtaskLocal;
  final GoalRemoteDataSource _goalRemote;
  final TaskRemoteDataSource _taskRemote;
  final SubtaskRemoteDataSource _subtaskRemote;

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  SyncService({
    required GoalLocalDataSource goalLocal,
    required TaskLocalDataSource taskLocal,
    required SubtaskLocalDataSource subtaskLocal,
    required GoalRemoteDataSource goalRemote,
    required TaskRemoteDataSource taskRemote,
    required SubtaskRemoteDataSource subtaskRemote,
  })  : _goalLocal = goalLocal,
        _taskLocal = taskLocal,
        _subtaskLocal = subtaskLocal,
        _goalRemote = goalRemote,
        _taskRemote = taskRemote,
        _subtaskRemote = subtaskRemote;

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
      final taskIdMap = await syncCreatedTasks(goalIdMap);

      // Step 3: Create Subtasks
      await syncCreatedSubtasks(taskIdMap);

      // Step 4: Update Goals
      await syncUpdatedGoals();

      // Step 5: Update Tasks
      await syncUpdatedTasks(goalIdMap);

      // Step 6: Update Subtasks
      await syncUpdatedSubtasks();

      // Step 7: Delete Subtasks
      await syncDeletedSubtasks();

      // Step 8: Delete Tasks
      await syncDeletedTasks();

      // Step 9: Delete Goals
      await syncDeletedGoals();

      // Step 10: Download and Merge Goals from Server
      final serverGoalIdToLocalIdMap = await downloadAndMergeGoals();

      // Step 11: Download and Merge Tasks from Server
      final serverTaskIdToLocalIdMap = await downloadAndMergeTasks(serverGoalIdToLocalIdMap);

      // Step 12: Download and Merge Subtasks from Server
      await downloadAndMergeSubtasks(serverTaskIdToLocalIdMap);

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

  Future<Map<int, int>> syncCreatedTasks(Map<int, int> goalIdMap) async {
    final Map<int, int> taskIdMap = {};
    final rawTasks = _taskLocal.getAllRawTasks();

    for (final t in rawTasks) {
      if (t.serverId != null) {
        taskIdMap[t.id] = t.serverId!;
      }
    }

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
          taskIdMap[task.id] = serverId;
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

    return taskIdMap;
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

  Future<Map<int, int>> downloadAndMergeTasks(
      Map<int, int> serverGoalIdToLocalIdMap) async {
    final Map<int, int> serverTaskIdToLocalIdMap = {};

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
          serverTaskIdToLocalIdMap[serverId] = localTask.id;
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
          serverTaskIdToLocalIdMap[serverId] = newId;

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

    return serverTaskIdToLocalIdMap;
  }

  Future<void> syncCreatedSubtasks(Map<int, int> taskIdMap) async {
    final rawSubtasks = _subtaskLocal.getAllRawSubtasks();
    final createdSubtasks = rawSubtasks
        .where((s) =>
            !s.isDeleted &&
            s.serverId == null &&
            (s.syncAction == SyncAction.create || s.syncStatus != 'synced'))
        .toList();

    if (kDebugMode) {
      print('[SYNC] Found ${createdSubtasks.length} pending Subtask creation(s).');
    }

    for (final subtask in createdSubtasks) {
      try {
        int? serverTaskId = taskIdMap[subtask.taskId];
        if (serverTaskId == null) {
          final localTask = _taskLocal.getTaskById(subtask.taskId);
          serverTaskId = localTask?.serverId;
        }

        if (serverTaskId == null) {
          if (kDebugMode) {
            print(
              '[SYNC] Skipping Subtask "${subtask.title}" - Parent Task (id: ${subtask.taskId}) has no serverId yet.',
            );
          }
          continue;
        }

        if (kDebugMode) {
          print(
            '[SYNC] Creating Subtask: "${subtask.title}" (local id: ${subtask.id}, parent serverId: $serverTaskId)...',
          );
        }

        final response = await _subtaskRemote.createSubtask(
          title: subtask.title,
          taskId: serverTaskId,
          isCompleted: subtask.isCompleted,
          clientUuid: subtask.clientUuid,
        );

        final serverId = response['id'] as int?;
        if (serverId != null) {
          if (kDebugMode) {
            print('[SYNC] Subtask Created -> serverId=$serverId');
          }
          final updated = subtask.copyWith(
            serverId: serverId,
            syncStatus: 'synced',
            syncAction: SyncAction.none,
          );
          await _subtaskLocal.updateSubtaskModel(updated);
        }
      } catch (e) {
        if (kDebugMode) {
          print('[SYNC] Failed to create Subtask "${subtask.title}": $e');
        }
        final failedSubtask = subtask.copyWith(syncStatus: 'failed');
        await _subtaskLocal.updateSubtaskModel(failedSubtask);
      }
    }
  }

  Future<void> syncUpdatedSubtasks() async {
    final rawSubtasks = _subtaskLocal.getAllRawSubtasks();
    final updatedSubtasks = rawSubtasks
        .where((s) =>
            !s.isDeleted &&
            s.serverId != null &&
            (s.syncAction == SyncAction.update || s.syncStatus == 'failed'))
        .toList();

    if (kDebugMode) {
      print('[SYNC] Found ${updatedSubtasks.length} pending Subtask update(s).');
    }

    for (final subtask in updatedSubtasks) {
      try {
        if (kDebugMode) {
          print(
            '[SYNC] Updating Subtask: "${subtask.title}" (serverId: ${subtask.serverId})...',
          );
        }

        await _subtaskRemote.updateSubtask(
          subtask.serverId!,
          title: subtask.title,
          isCompleted: subtask.isCompleted,
        );

        final updated = subtask.copyWith(
          syncStatus: 'synced',
          syncAction: SyncAction.none,
        );
        await _subtaskLocal.updateSubtaskModel(updated);
      } catch (e) {
        if (kDebugMode) {
          print('[SYNC] Failed to update Subtask "${subtask.title}": $e');
        }
        final failedSubtask = subtask.copyWith(syncStatus: 'failed');
        await _subtaskLocal.updateSubtaskModel(failedSubtask);
      }
    }
  }

  Future<void> syncDeletedSubtasks() async {
    final rawSubtasks = _subtaskLocal.getAllRawSubtasks();
    final deletedSubtasks = rawSubtasks.where((s) => s.isDeleted).toList();

    if (kDebugMode) {
      print('[SYNC] Found ${deletedSubtasks.length} pending Subtask deletion(s).');
    }

    for (final subtask in deletedSubtasks) {
      if (subtask.serverId == null) {
        await _subtaskLocal.hardDeleteSubtask(subtask.id);
        continue;
      }

      try {
        if (kDebugMode) {
          print(
            '[SYNC] Deleting Subtask: "${subtask.title}" (serverId: ${subtask.serverId})...',
          );
        }

        await _subtaskRemote.deleteSubtask(subtask.serverId!);
        await _subtaskLocal.hardDeleteSubtask(subtask.id);
      } catch (e) {
        if (kDebugMode) {
          print('[SYNC] Failed to delete Subtask "${subtask.title}": $e');
        }
        final failedSubtask = subtask.copyWith(
          syncStatus: 'failed',
          syncAction: SyncAction.delete,
        );
        await _subtaskLocal.updateSubtaskModel(failedSubtask);
      }
    }
  }

  Future<void> downloadAndMergeSubtasks(
      Map<int, int> serverTaskIdToLocalIdMap) async {
    if (kDebugMode) {
      print('[SYNC] Fetching Subtasks from server for download & merge...');
    }

    try {
      final remoteSubtasks = await _subtaskRemote.getSubtasks();
      if (kDebugMode) {
        print('[SYNC] Received ${remoteSubtasks.length} Subtask(s) from server.');
      }

      final Set<int> remoteServerIds = {};

      for (final remoteSubtask in remoteSubtasks) {
        final int serverId = remoteSubtask['id'] as int;
        remoteServerIds.add(serverId);

        final String title = remoteSubtask['title'] as String? ?? '';
        final bool isCompleted = remoteSubtask['isCompleted'] as bool? ?? false;
        final String? clientUuid = remoteSubtask['clientUuid'] as String?;
        final int serverTaskId = remoteSubtask['taskId'] as int;

        int? localTaskId = serverTaskIdToLocalIdMap[serverTaskId];
        if (localTaskId == null) {
          final localTask = _taskLocal.getTaskByServerId(serverTaskId);
          localTaskId = localTask?.id;
        }

        if (localTaskId == null) {
          if (kDebugMode) {
            print(
              '[SYNC] Cannot associate remote Subtask "$title" (serverId: $serverId) - Local task not found for serverTaskId $serverTaskId.',
            );
          }
          continue;
        }

        SubtaskHiveModel? localSubtask;
        if (clientUuid != null && clientUuid.isNotEmpty) {
          localSubtask = _subtaskLocal.getSubtaskByClientUuid(clientUuid);
        }
        localSubtask ??= _subtaskLocal.getSubtaskByServerId(serverId);

        if (localSubtask != null) {
          // Conflict check: Local wins if pending or un-synced
          if (localSubtask.syncStatus == 'pending' ||
              localSubtask.syncAction != SyncAction.none) {
            if (kDebugMode) {
              print(
                '[SYNC] Local Subtask "${localSubtask.title}" has pending changes. Preserving local version.',
              );
            }
            if (localSubtask.serverId == null) {
              final updatedWithServerId = localSubtask.copyWith(serverId: serverId);
              await _subtaskLocal.updateSubtaskModel(updatedWithServerId);
            }
          } else {
            if (kDebugMode) {
              print(
                '[SYNC] Overwriting local Subtask "${localSubtask.title}" with server data.',
              );
            }
            final updatedSubtask = localSubtask.copyWith(
              title: title,
              isCompleted: isCompleted,
              taskId: localTaskId,
              serverId: serverId,
              clientUuid: (clientUuid != null && clientUuid.isNotEmpty)
                  ? clientUuid
                  : localSubtask.clientUuid,
              syncStatus: 'synced',
              syncAction: SyncAction.none,
              isDeleted: false,
            );
            await _subtaskLocal.updateSubtaskModel(updatedSubtask);
          }
        } else {
          final newId = _subtaskLocal.generateId();
          if (kDebugMode) {
            print(
              '[SYNC] Inserting new remote Subtask "$title" (serverId: $serverId) into local Hive as id $newId...',
            );
          }
          final newSubtask = SubtaskHiveModel(
            id: newId,
            title: title,
            isCompleted: isCompleted,
            taskId: localTaskId,
            serverId: serverId,
            clientUuid: clientUuid,
            syncStatus: 'synced',
            syncAction: SyncAction.none,
            isDeleted: false,
          );
          await _subtaskLocal.updateSubtaskModel(newSubtask);
        }
      }

      // Cleanup step: Remove synced local subtasks whose serverId is NOT in server response
      final allLocalSubtasks = _subtaskLocal.getAllRawSubtasks();
      for (final localSubtask in allLocalSubtasks) {
        if (localSubtask.serverId != null &&
            !remoteServerIds.contains(localSubtask.serverId) &&
            localSubtask.syncStatus == 'synced' &&
            localSubtask.syncAction == SyncAction.none) {
          if (kDebugMode) {
            print(
              '[SYNC] Subtask "${localSubtask.title}" (serverId: ${localSubtask.serverId}) was deleted on server. Hard deleting locally.',
            );
          }
          await _subtaskLocal.hardDeleteSubtask(localSubtask.id);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('[SYNC] Error during Subtasks download & merge: $e');
      }
      rethrow;
    }
  }
}

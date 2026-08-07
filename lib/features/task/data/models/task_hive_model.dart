import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/task_entity.dart';
import 'package:frameflow/features/sync/enums/sync_action.dart';

part 'task_hive_model.g.dart';

@HiveType(typeId: 3)
class TaskHiveModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final int? goalId;

  @HiveField(4)
  final bool isCompleted;

  @HiveField(5)
  final int? priorityId;

  @HiveField(6)
  final int? statusId;

  @HiveField(7)
  final String? priorityName;

  @HiveField(8)
  final String? statusName;

  @HiveField(9)
  final String? goalName;

  @HiveField(10)
  final DateTime? dueDate;

  @HiveField(11)
  final int? serverId;

  @HiveField(12)
  final String clientUuid;

  @HiveField(13)
  final String syncStatus;

  @HiveField(14)
  final bool isDeleted;

  @HiveField(15)
  final DateTime? deletedAt;

  @HiveField(16)
  final SyncAction syncAction;

  @HiveField(17)
  final int? notificationId;

  @HiveField(18)
  final String recurrenceType;

  bool get isSynced =>
      serverId != null && syncStatus == 'synced' && syncAction == SyncAction.none && !isDeleted;

  TaskHiveModel({
    required this.id,
    required this.title,
    this.description = '',
    this.goalId,
    this.isCompleted = false,
    this.priorityId,
    this.statusId,
    this.priorityName,
    this.statusName,
    this.goalName,
    this.dueDate,
    this.serverId,
    String? clientUuid,
    String? syncStatus,
    this.isDeleted = false,
    this.deletedAt,
    SyncAction? syncAction,
    int? notificationId,
    String? recurrenceType,
  })  : notificationId = notificationId ?? id,
        recurrenceType = (recurrenceType == null || recurrenceType.isEmpty)
            ? 'none'
            : recurrenceType,
        clientUuid = (clientUuid == null || clientUuid.isEmpty)
            ? const Uuid().v4()
            : clientUuid,
        syncStatus = (syncStatus == null || syncStatus.isEmpty)
            ? 'pending'
            : syncStatus,
        syncAction = syncAction ??
            (serverId == null
                ? SyncAction.create
                : (syncStatus == 'synced'
                    ? SyncAction.none
                    : SyncAction.create));

  factory TaskHiveModel.fromEntity(
    TaskEntity entity, {
    int? serverId,
    String? clientUuid,
    String? syncStatus,
    bool isDeleted = false,
    DateTime? deletedAt,
    SyncAction? syncAction,
    int? notificationId,
    String? recurrenceType,
  }) {
    return TaskHiveModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      goalId: entity.goalId,
      isCompleted: entity.isCompleted,
      priorityId: entity.priorityId,
      statusId: entity.statusId,
      priorityName: entity.priorityName,
      statusName: entity.statusName,
      goalName: entity.goalName,
      dueDate: entity.dueDate,
      serverId: serverId,
      clientUuid: clientUuid,
      syncStatus: syncStatus,
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      syncAction: syncAction,
      notificationId: notificationId ?? entity.notificationId ?? entity.id,
      recurrenceType: recurrenceType ?? entity.recurrenceType,
    );
  }

  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      goalId: goalId,
      isCompleted: isCompleted,
      priorityId: priorityId,
      statusId: statusId,
      priorityName: priorityName,
      statusName: statusName,
      goalName: goalName,
      dueDate: dueDate,
      notificationId: notificationId ?? id,
      recurrenceType: recurrenceType,
    );
  }

  TaskHiveModel copyWith({
    int? id,
    String? title,
    String? description,
    int? goalId,
    bool? isCompleted,
    int? priorityId,
    int? statusId,
    String? priorityName,
    String? statusName,
    String? goalName,
    Object? dueDate = _undefined,
    int? serverId,
    String? clientUuid,
    String? syncStatus,
    bool? isDeleted,
    DateTime? deletedAt,
    SyncAction? syncAction,
    int? notificationId,
    String? recurrenceType,
  }) {
    return TaskHiveModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      goalId: goalId ?? this.goalId,
      isCompleted: isCompleted ?? this.isCompleted,
      priorityId: priorityId ?? this.priorityId,
      statusId: statusId ?? this.statusId,
      priorityName: priorityName ?? this.priorityName,
      statusName: statusName ?? this.statusName,
      goalName: goalName ?? this.goalName,
      dueDate: dueDate == _undefined ? this.dueDate : dueDate as DateTime?,
      serverId: serverId ?? this.serverId,
      clientUuid: clientUuid ?? this.clientUuid,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      syncAction: syncAction ?? this.syncAction,
      notificationId: notificationId ?? this.notificationId,
      recurrenceType: recurrenceType ?? this.recurrenceType,
    );
  }
}

const _undefined = Object();

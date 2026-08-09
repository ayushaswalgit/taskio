import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/subtask_entity.dart';
import 'package:frameflow/features/sync/enums/sync_action.dart';

part 'subtask_hive_model.g.dart';

@HiveType(typeId: 5)
class SubtaskHiveModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final bool isCompleted;

  @HiveField(3)
  final int taskId;

  @HiveField(4)
  final String? taskClientUuid;

  @HiveField(5)
  final int? serverId;

  @HiveField(6)
  final String clientUuid;

  @HiveField(7)
  final String syncStatus;

  @HiveField(8)
  final bool isDeleted;

  @HiveField(9)
  final DateTime? deletedAt;

  @HiveField(10)
  final SyncAction syncAction;

  bool get isSynced =>
      serverId != null && syncStatus == 'synced' && syncAction == SyncAction.none && !isDeleted;

  SubtaskHiveModel({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.taskId,
    this.taskClientUuid,
    this.serverId,
    String? clientUuid,
    String? syncStatus,
    this.isDeleted = false,
    this.deletedAt,
    SyncAction? syncAction,
  })  : clientUuid = (clientUuid == null || clientUuid.isEmpty)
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

  factory SubtaskHiveModel.fromEntity(
    SubtaskEntity entity, {
    int? serverId,
    String? syncStatus,
    bool isDeleted = false,
    DateTime? deletedAt,
    SyncAction? syncAction,
  }) {
    return SubtaskHiveModel(
      id: entity.id,
      title: entity.title,
      isCompleted: entity.isCompleted,
      taskId: entity.taskId,
      taskClientUuid: entity.taskClientUuid,
      serverId: serverId,
      clientUuid: entity.clientUuid,
      syncStatus: syncStatus,
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      syncAction: syncAction,
    );
  }

  SubtaskEntity toEntity() {
    return SubtaskEntity(
      id: id,
      title: title,
      isCompleted: isCompleted,
      taskId: taskId,
      taskClientUuid: taskClientUuid,
      clientUuid: clientUuid,
    );
  }

  SubtaskHiveModel copyWith({
    int? id,
    String? title,
    bool? isCompleted,
    int? taskId,
    String? taskClientUuid,
    int? serverId,
    String? clientUuid,
    String? syncStatus,
    bool? isDeleted,
    DateTime? deletedAt,
    SyncAction? syncAction,
  }) {
    return SubtaskHiveModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      taskId: taskId ?? this.taskId,
      taskClientUuid: taskClientUuid ?? this.taskClientUuid,
      serverId: serverId ?? this.serverId,
      clientUuid: clientUuid ?? this.clientUuid,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      syncAction: syncAction ?? this.syncAction,
    );
  }
}

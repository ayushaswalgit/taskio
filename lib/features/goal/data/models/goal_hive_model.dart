import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/goal_entity.dart';
import 'package:frameflow/features/sync/enums/sync_action.dart';

part 'goal_hive_model.g.dart';

@HiveType(typeId: 2)
class GoalHiveModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final bool isCompleted;

  @HiveField(4)
  final String? color;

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

  GoalHiveModel({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.color,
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

  factory GoalHiveModel.fromEntity(
    GoalEntity entity, {
    int? serverId,
    String? clientUuid,
    String? syncStatus,
    bool isDeleted = false,
    DateTime? deletedAt,
    SyncAction? syncAction,
  }) {
    return GoalHiveModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      isCompleted: entity.isCompleted,
      color: entity.color,
      serverId: serverId,
      clientUuid: clientUuid,
      syncStatus: syncStatus,
      isDeleted: isDeleted,
      deletedAt: deletedAt,
      syncAction: syncAction,
    );
  }

  GoalEntity toEntity() {
    return GoalEntity(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted,
      color: color,
    );
  }

  GoalHiveModel copyWith({
    int? id,
    String? title,
    String? description,
    bool? isCompleted,
    String? color,
    int? serverId,
    String? clientUuid,
    String? syncStatus,
    bool? isDeleted,
    DateTime? deletedAt,
    SyncAction? syncAction,
  }) {
    return GoalHiveModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      color: color ?? this.color,
      serverId: serverId ?? this.serverId,
      clientUuid: clientUuid ?? this.clientUuid,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      syncAction: syncAction ?? this.syncAction,
    );
  }
}


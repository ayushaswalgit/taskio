import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/goal_entity.dart';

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

  bool get isSynced => serverId != null && syncStatus == 'synced';

  GoalHiveModel({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.color,
    this.serverId,
    String? clientUuid,
    String? syncStatus,
  })  : clientUuid = (clientUuid == null || clientUuid.isEmpty)
            ? const Uuid().v4()
            : clientUuid,
        syncStatus = (syncStatus == null || syncStatus.isEmpty)
            ? 'pending'
            : syncStatus;

  factory GoalHiveModel.fromEntity(
    GoalEntity entity, {
    int? serverId,
    String? clientUuid,
    String? syncStatus,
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
    );
  }
}


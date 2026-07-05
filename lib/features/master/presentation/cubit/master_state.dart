import 'package:equatable/equatable.dart';

import '../../domain/entities/priority_entity.dart';
import '../../domain/entities/task_status_entity.dart';

enum MasterStatus {
  initial,
  loading,
  success,
  error,
}

class MasterState extends Equatable {
  const MasterState({
    this.status = MasterStatus.initial,
    this.priorities = const [],
    this.taskStatuses = const [],
    this.errorMessage = '',
  });

  final MasterStatus status;
  final List<PriorityEntity> priorities;
  final List<TaskStatusEntity> taskStatuses;
  final String errorMessage;

  MasterState copyWith({
    MasterStatus? status,
    List<PriorityEntity>? priorities,
    List<TaskStatusEntity>? taskStatuses,
    String? errorMessage,
  }) {
    return MasterState(
      status: status ?? this.status,
      priorities: priorities ?? this.priorities,
      taskStatuses: taskStatuses ?? this.taskStatuses,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    priorities,
    taskStatuses,
    errorMessage,
  ];
}
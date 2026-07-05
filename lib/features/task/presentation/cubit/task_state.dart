import 'package:equatable/equatable.dart';

import '../../domain/entities/task_entity.dart';

enum TaskStatus { initial, loading, success, error }

class TaskState extends Equatable {
  const TaskState({
    this.status = TaskStatus.initial,
    this.tasks = const [],
    this.errorMessage = '',
    this.activeGoalId,
  });

  final TaskStatus status;
  final List<TaskEntity> tasks;
  final String errorMessage;
  final int? activeGoalId;

  bool get isLoading => status == TaskStatus.loading;

  TaskState copyWith({
    TaskStatus? status,
    List<TaskEntity>? tasks,
    String? errorMessage,
    int? activeGoalId,
    bool clearActiveGoalId = false,
  }) {
    return TaskState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      errorMessage: errorMessage ?? this.errorMessage,
      activeGoalId: clearActiveGoalId ? null : (activeGoalId ?? this.activeGoalId),
    );
  }

  @override
  List<Object?> get props => [status, tasks, errorMessage, activeGoalId];
}

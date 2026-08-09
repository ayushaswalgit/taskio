import 'package:equatable/equatable.dart';
import '../../domain/entities/subtask_entity.dart';

abstract class SubtaskState extends Equatable {
  const SubtaskState();

  @override
  List<Object?> get props => [];
}

class SubtaskInitial extends SubtaskState {}

class SubtaskLoading extends SubtaskState {}

class SubtaskLoaded extends SubtaskState {
  final List<SubtaskEntity> subtasks;
  final int taskId;

  const SubtaskLoaded({
    required this.subtasks,
    required this.taskId,
  });

  int get completedCount => subtasks.where((s) => s.isCompleted).length;
  int get totalCount => subtasks.length;
  double get progress => totalCount == 0 ? 0.0 : completedCount / totalCount;
  bool get isAllCompleted => totalCount > 0 && completedCount == totalCount;

  @override
  List<Object?> get props => [subtasks, taskId];
}

class SubtaskError extends SubtaskState {
  final String message;

  const SubtaskError(this.message);

  @override
  List<Object?> get props => [message];
}

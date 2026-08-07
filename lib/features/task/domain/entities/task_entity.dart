import 'package:equatable/equatable.dart';

class TaskEntity extends Equatable {
  const TaskEntity({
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
    this.notificationId,
  });

  final int id;
  final String title;
  final String description;
  final int? goalId;
  final bool isCompleted;
  final int? priorityId;
  final int? statusId;
  final String? priorityName;
  final String? statusName;
  final String? goalName;
  final DateTime? dueDate;
  final int? notificationId;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        goalId,
        isCompleted,
        priorityId,
        statusId,
        priorityName,
        statusName,
        goalName,
        dueDate,
        notificationId,
      ];
}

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
    this.recurrenceType = 'none',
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
  final String recurrenceType;

  bool get isRecurring => recurrenceType != 'none' && recurrenceType.isNotEmpty;

  TaskEntity copyWith({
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
    DateTime? dueDate,
    int? notificationId,
    String? recurrenceType,
  }) {
    return TaskEntity(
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
      dueDate: dueDate ?? this.dueDate,
      notificationId: notificationId ?? this.notificationId,
      recurrenceType: recurrenceType ?? this.recurrenceType,
    );
  }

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
        recurrenceType,
      ];
}

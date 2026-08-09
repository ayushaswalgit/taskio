import 'package:equatable/equatable.dart';

class SubtaskEntity extends Equatable {
  const SubtaskEntity({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.taskId,
    this.taskClientUuid,
    required this.clientUuid,
  });

  final int id;
  final String title;
  final bool isCompleted;
  final int taskId;
  final String? taskClientUuid;
  final String clientUuid;

  SubtaskEntity copyWith({
    int? id,
    String? title,
    bool? isCompleted,
    int? taskId,
    String? taskClientUuid,
    String? clientUuid,
  }) {
    return SubtaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      taskId: taskId ?? this.taskId,
      taskClientUuid: taskClientUuid ?? this.taskClientUuid,
      clientUuid: clientUuid ?? this.clientUuid,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        isCompleted,
        taskId,
        taskClientUuid,
        clientUuid,
      ];
}

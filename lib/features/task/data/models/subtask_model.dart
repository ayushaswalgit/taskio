import '../../domain/entities/subtask_entity.dart';

class SubtaskModel {
  final int id;
  final String title;
  final bool isCompleted;
  final int taskId;
  final String? clientUuid;
  final DateTime createdAt;
  final DateTime updatedAt;

  SubtaskModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.taskId,
    this.clientUuid,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SubtaskModel.fromJson(Map<String, dynamic> json) {
    return SubtaskModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
      taskId: json['taskId'] as int,
      clientUuid: json['clientUuid'] as String?,
      createdAt: DateTime.parse(json['createdAt'].toString()),
      updatedAt: DateTime.parse(json['updatedAt'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'taskId': taskId,
      'clientUuid': clientUuid,
    };
  }

  SubtaskEntity toEntity() {
    return SubtaskEntity(
      id: id,
      title: title,
      isCompleted: isCompleted,
      taskId: taskId,
      clientUuid: clientUuid ?? '',
    );
  }
}

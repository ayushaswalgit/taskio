import '../../domain/entities/task_status_entity.dart';

class TaskStatusModel {
  const TaskStatusModel({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory TaskStatusModel.fromJson(Map<String, dynamic> json) {
    return TaskStatusModel(
      id: json['id'] as int,
      name: (json['name'] ?? '').toString(),
    );
  }

  TaskStatusEntity toEntity() {
    return TaskStatusEntity(
      id: id,
      name: name,
    );
  }
}
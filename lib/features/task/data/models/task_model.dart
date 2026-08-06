import '../../domain/entities/task_entity.dart';

class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.goalId,
    required this.isCompleted,
    this.priorityId,
    this.statusId,
    this.priorityName,
    this.statusName,
    this.goalName,
    this.dueDate,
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

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final priorityRef = json['priority'];
    final statusRef = json['status'] ?? json['taskStatus'];
    final goalRef = json['goal'];

    return TaskModel(
      id: _parseInt(json['id']),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      goalId: _parseOptionalInt(json['goalId'] ?? json['goal_id']) ?? _nestedId(goalRef),
      isCompleted: json['isCompleted'] == true ||
          json['completed'] == true ||
          json['is_completed'] == true,
      priorityId: _parseOptionalInt(json['priorityId']) ?? _nestedId(priorityRef),
      statusId: _parseOptionalInt(json['statusId']) ?? _nestedId(statusRef),
      priorityName: _nestedName(priorityRef),
      statusName: _nestedName(statusRef),
      goalName: _nestedName(goalRef),
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'].toString())
          : null,
    );
  }

  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      goalId: goalId,
      isCompleted: isCompleted,
      priorityId: priorityId,
      statusId: statusId,
      priorityName: priorityName,
      statusName: statusName,
      goalName: goalName,
      dueDate: dueDate,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String && value.isNotEmpty) return int.parse(value);
    throw FormatException('Invalid id value: $value');
  }

  static int? _parseOptionalInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      if (value.isEmpty) return null;
      return int.parse(value);
    }
    return null;
  }

  static int? _nestedId(dynamic value) {
    if (value is Map) return _parseOptionalInt(value['id']);
    return null;
  }

  static String? _nestedName(dynamic value) {
    if (value is Map) {
      final name = value['name'] ?? value['title'];
      if (name == null) return null;
      final text = name.toString();
      return text.isEmpty ? null : text;
    }
    return null;
  }
}

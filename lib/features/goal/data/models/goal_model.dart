import '../../domain/entities/goal_entity.dart';

class GoalModel {
  const GoalModel({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this .color,
  });

  final int  id;
  final String title;
  final String color ;
  final String description;
  final bool isCompleted;

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(

      color: (json['color'] ?? 'blue').toString(),
      id: (json['id'] as num).toInt(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      isCompleted: json['isCompleted'] == true ||
          json['completed'] == true ||
          json['is_completed'] == true,
    );
  }

  GoalEntity toEntity() {
    return GoalEntity(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted,
      color: color
    );
  }
}

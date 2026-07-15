class ReminderEntity {
  final int id;
  final String title;
  final String description;
  final DateTime reminderTime;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ReminderEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.reminderTime,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  ReminderEntity copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? reminderTime,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReminderEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      reminderTime: reminderTime ?? this.reminderTime,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
/// Status of an individual task item.
enum TaskStatus { pending, inProgress, completed }

/// Model for a task item shown in Today Task section or featured card.
class TaskModel {
  final String id;
  final String title;
  final String category; // e.g. "Morning Task"
  final DateTime date;
  final String duration; // e.g. "4 Hours"
  final String breakDuration; // e.g. "20 min break"
  final double progressPercent; // 0.0 – 1.0
  final String startTime; // e.g. "10:00AM"
  final String endTime; // e.g. "12:00AM"
  final TaskStatus status;
  final bool isStarred;

  const TaskModel({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.duration,
    required this.breakDuration,
    required this.progressPercent,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.isStarred = false,
  });
}

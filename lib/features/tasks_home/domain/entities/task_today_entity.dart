import 'package:equatable/equatable.dart';

class TaskTodayEntity extends Equatable {
  const TaskTodayEntity({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.timeLabel,
    required this.isCompleted,
  });

  final int id;
  final String title;
  final String dateLabel;
  final String timeLabel;
  final bool isCompleted;

  @override
  List<Object?> get props => [id, title, dateLabel, timeLabel, isCompleted];
}

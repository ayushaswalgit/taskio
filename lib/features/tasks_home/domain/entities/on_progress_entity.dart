import 'package:equatable/equatable.dart';

class OnProgressEntity extends Equatable {
  const OnProgressEntity({
    required this.title,
    required this.description,
    required this.dateLabel,
    required this.projectCount,
    required this.taskCount,
    required this.progress,
    this.isFeatured = true,
  });

  final String title;
  final String description;
  final String dateLabel;
  final int projectCount;
  final int taskCount;
  final double progress;
  final bool isFeatured;

  int get progressPercent => (progress * 100).clamp(0, 100).round();

  @override
  List<Object?> get props =>
      [title, description, dateLabel, projectCount, taskCount, progress, isFeatured];
}

import 'package:equatable/equatable.dart';

class CategoryTabEntity extends Equatable {
  const CategoryTabEntity({
    required this.label,
    required this.count,
    this.goalId,
  });

  final String label;
  final int count;

  /// null = "All" tab; otherwise filter tasks by this goal id.
  final int? goalId;

  String get displayLabel => count > 0 ? '$label ($count)' : label;

  @override
  List<Object?> get props => [label, count, goalId];
}

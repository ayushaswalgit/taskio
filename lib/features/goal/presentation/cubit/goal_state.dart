import 'package:equatable/equatable.dart';

import '../../domain/entities/goal_entity.dart';

enum GoalStatus { initial, loading, success, error }

class GoalState extends Equatable {
  const GoalState({
    this.status = GoalStatus.initial,
    this.goals = const [],
    this.errorMessage = '',
    this.createdGoal
  });

  final GoalStatus status;
  final List<GoalEntity> goals;
  final GoalEntity? createdGoal;
  final String errorMessage;

  bool get isLoading => status == GoalStatus.loading;

  GoalState copyWith({
    GoalStatus? status,
    List<GoalEntity>? goals,
    String? errorMessage,
     GoalEntity ?createdGoal,
  }) {
    return GoalState(
      status: status ?? this.status,
      goals: goals ?? this.goals,
      errorMessage: errorMessage ?? this.errorMessage,
      createdGoal: createdGoal?? this.createdGoal,
    );
  }

  @override
  List<Object?> get props => [status, goals, errorMessage,createdGoal];
}

import '../../../goal/domain/entities/goal_entity.dart';
import '../../../task/domain/entities/task_entity.dart';
import '../../../user/domain/entities/user_entity.dart';

class HomeDashboardEntity {
  const HomeDashboardEntity({
    required this.user,
    required this.currentGoal,
    required this.todayTasks,
  });

  final UserEntity user;

  final GoalEntity? currentGoal;

  final List<TaskEntity> todayTasks;

  int get completedTasks => todayTasks.where((e) => e.isCompleted).length;

  int get pendingTasks => todayTasks.where((e) => !e.isCompleted).length;

  double get progress {
    if (todayTasks.isEmpty) return 0;

    return completedTasks / todayTasks.length;
  }
}

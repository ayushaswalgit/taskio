import '../../../goal/domain/entities/goal_entity.dart';
import '../../../task/domain/entities/due_date_category.dart';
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

  int get todayCount =>
      todayTasks.where((e) => e.dueDateCategory == DueDateCategory.today).length;

  int get upcomingCount =>
      todayTasks.where((e) => e.dueDateCategory == DueDateCategory.upcoming).length;

  int get overdueCount =>
      todayTasks.where((e) => e.dueDateCategory == DueDateCategory.overdue).length;

  int get completedCount =>
      todayTasks.where((e) => e.dueDateCategory == DueDateCategory.completed).length;

  int get noDueDateCount =>
      todayTasks.where((e) => e.dueDateCategory == DueDateCategory.noDueDate).length;

  int get completedTasks => completedCount;

  int get pendingTasks => todayTasks.length - completedCount;

  double get progress {
    if (todayTasks.isEmpty) return 0;
    return completedTasks / todayTasks.length;
  }

  List<TaskEntity> get currentGoalTasks {
    if (currentGoal == null) return const [];
    return todayTasks.where((t) => t.goalId == currentGoal!.id).toList();
  }

  int get goalTotalTasks => currentGoalTasks.length;
  int get goalCompletedTasks => currentGoalTasks.where((e) => e.isCompleted).length;
  int get goalPendingTasks => goalTotalTasks - goalCompletedTasks;

  double get goalProgress {
    if (goalTotalTasks == 0) return 0.0;
    return goalCompletedTasks / goalTotalTasks;
  }
}

import '../../../goal/domain/repositories/goal_repository.dart';
import '../../../task/domain/repositories/task_repository.dart';
import '../../../user/domain/repositories/cached_user_repository.dart';
import '../../../user/domain/repositories/user_repository.dart';
import '../entities/home_dashboard_entity.dart';

class LoadHomeDashboardUseCase {

  LoadHomeDashboardUseCase({
    required CachedUserRepository  cachedUserRepository,
    required GoalRepository goalRepository,
    required TaskRepository taskRepository,
  })  : _cachedUserRepository = cachedUserRepository,
        _goalRepository = goalRepository,
        _taskRepository = taskRepository;
  final CachedUserRepository _cachedUserRepository;
  final GoalRepository _goalRepository;
  final TaskRepository _taskRepository;

  Future<HomeDashboardEntity> call() async {
    final user = await _cachedUserRepository.getCachedUser();
    if (user == null) {
      throw Exception('User not found');
    }
    final goals = await _goalRepository.getGoals();
    final tasks = await _taskRepository.getTasks();
    final currentGoal = goals.isNotEmpty ? goals.first : null;
    final todayTasks = tasks;
    return HomeDashboardEntity(
      user: user,
      currentGoal: currentGoal,
      todayTasks: todayTasks,
    );
  }
}
import '../../../goal/domain/entities/goal_entity.dart';
import '../../../goal/domain/repositories/goal_repository.dart';
import '../../../task/domain/entities/task_entity.dart';
import '../../../task/domain/repositories/task_repository.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../../../user/domain/repositories/cached_user_repository.dart';
import '../entities/category_tab_entity.dart';
import '../entities/on_progress_entity.dart';
import '../entities/task_today_entity.dart';

/// Aggregates Hive user + API tasks/goals into view-ready home data.
///
/// Single use case keeps UI cubit thin and testable without multiple emits.
class LoadTasksHomeUseCase {
  const LoadTasksHomeUseCase({
    required CachedUserRepository cachedUserRepository,
    required TaskRepository taskRepository,
    required GoalRepository goalRepository,
  })  : _cachedUserRepository = cachedUserRepository,
        _taskRepository = taskRepository,
        _goalRepository = goalRepository;

  final CachedUserRepository _cachedUserRepository;
  final TaskRepository _taskRepository;
  final GoalRepository _goalRepository;

  static const _fallbackCategories = [
    'All',
    'Workspace',
    'Portfolio',
    'Personal',
    'Focus',
  ];

  Future<TasksHomeData> call() async {
    final user = await _cachedUserRepository.getCachedUser() ?? _guestUser();
    final tasks = await _taskRepository.getTasks();
    final goals = await _goalRepository.getGoals();

    final categories = _buildCategories(tasks: tasks, goals: goals);
    final onProgress = _buildOnProgress(tasks: tasks, goals: goals);
    final todayTasks = _buildTodayTasks(tasks: tasks, category: categories.first);

    final pendingCount = tasks.where((t) => !t.isCompleted).length;

    return TasksHomeData(
      user: user,
      pendingTaskCount: pendingCount,
      categories: categories,
      onProgress: onProgress,
      todayTasks: todayTasks,
      allTasks: tasks,
      goals: goals,
    );
  }

  UserEntity _guestUser() {
    return const UserEntity(
      id: '',
      name: '',
      email: '',
    );
  }

  List<CategoryTabEntity> _buildCategories({
    required List<TaskEntity> tasks,
    required List<GoalEntity> goals,
  }) {
    if (goals.isNotEmpty) {
      final tabs = <CategoryTabEntity>[
        CategoryTabEntity(
          label: 'All',
          count: tasks.where((t) => !t.isCompleted).length,
        ),
      ];
      for (final goal in goals) {
        final count = tasks.where((t) => t.goalId == goal.id && !t.isCompleted).length;
        tabs.add(
          CategoryTabEntity(
            label: goal.title.isEmpty ? 'Goal' : goal.title,
            count: count,
            goalId: goal.id,
          ),
        );
      }
      return tabs;
    }

    return _fallbackCategories.map((label) {
      if (label == 'All') {
        return CategoryTabEntity(
          label: label,
          count: tasks.where((t) => !t.isCompleted).length,
        );
      }
      final index = _fallbackCategories.indexOf(label);
      final count = tasks
          .where((t) => !t.isCompleted && t.id.hashCode % 4 == (index - 1))
          .length;
      return CategoryTabEntity(label: label, count: count);
    }).toList();
  }

  OnProgressEntity _buildOnProgress({
    required List<TaskEntity> tasks,
    required List<GoalEntity> goals,
  }) {
    if (goals.isEmpty) {
      final pending = tasks.where((t) => !t.isCompleted).toList();
      final completed = tasks.where((t) => t.isCompleted).length;
      final total = tasks.length;
      final progress = total == 0 ? 0.0 : completed / total;
      final featured = pending.isNotEmpty ? pending.first : null;

      return OnProgressEntity(
        title: featured?.title ?? 'No active project',
        description: featured?.description.isNotEmpty == true
            ? featured!.description
            : 'Create a task to get started.',
        dateLabel: _todayLabel(),
        projectCount: 0,
        taskCount: pending.length,
        progress: progress,
        isFeatured: featured != null,
      );
    }

    GoalEntity? featuredGoal;
    for (final goal in goals) {
      if (!goal.isCompleted) {
        featuredGoal = goal;
        break;
      }
    }
    featuredGoal ??= goals.first;

    final goalTasks = tasks.where((t) => t.goalId == featuredGoal!.id).toList();
    final completed = goalTasks.where((t) => t.isCompleted).length;
    final total = goalTasks.length;
    final progress = total == 0 ? 0.0 : completed / total;

    return OnProgressEntity(
      title: featuredGoal.title.isEmpty ? 'Untitled goal' : featuredGoal.title,
      description: featuredGoal.description.isEmpty
          ? 'Keep working on this goal.'
          : featuredGoal.description,
      dateLabel: _todayLabel(),
      projectCount: goals.length,
      taskCount: goalTasks.where((t) => !t.isCompleted).length,
      progress: progress,
    );
  }

  List<TaskTodayEntity> _buildTodayTasks({
    required List<TaskEntity> tasks,
    required CategoryTabEntity category,
  }) {
    final filtered = _filterTasks(tasks, category);
    return filtered
        .take(8)
        .map(
          (t) => TaskTodayEntity(
            id: t.id,
            title: t.title,
            dateLabel: _todayLabel(),
            timeLabel: t.description.isNotEmpty
                ? t.description
                : (t.isCompleted ? 'Completed' : 'Pending'),
            isCompleted: t.isCompleted,
          ),
        )
        .toList(growable: false);
  }

  List<TaskEntity> _filterTasks(List<TaskEntity> tasks, CategoryTabEntity category) {
    if (category.goalId == null) {
      if (category.label == 'All') {
        return tasks;
      }
      final index = _fallbackCategories.indexOf(category.label);
      if (index <= 0) return tasks;
      return tasks.where((t) => t.id.hashCode % 4 == (index - 1)).toList();
    }
    return tasks.where((t) => t.goalId == category.goalId).toList();
  }

  String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${now.day} ${months[now.month - 1]}, ${now.year}';
  }
}

class TasksHomeData {
  const TasksHomeData({
    required this.user,
    required this.pendingTaskCount,
    required this.categories,
    required this.onProgress,
    required this.todayTasks,
    required this.allTasks,
    required this.goals,
  });

  final UserEntity user;
  final int pendingTaskCount;
  final List<CategoryTabEntity> categories;
  final OnProgressEntity onProgress;
  final List<TaskTodayEntity> todayTasks;
  final List<TaskEntity> allTasks;
  final List<GoalEntity> goals;
}

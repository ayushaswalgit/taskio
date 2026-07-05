import 'package:equatable/equatable.dart';

import '../../../goal/domain/entities/goal_entity.dart';
import '../../../task/domain/entities/task_entity.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../../domain/entities/category_tab_entity.dart';
import '../../domain/entities/on_progress_entity.dart';
import '../../domain/entities/task_today_entity.dart';

enum TasksHomeStatus { initial, loading, success, error }

class TasksHomeState extends Equatable {
  const TasksHomeState({
    this.status = TasksHomeStatus.initial,
    this.user = const UserEntity(id: '', name: '', email: ''),
    this.pendingTaskCount = 0,
    this.categories = const [],
    this.categoryIndex = 0,
    this.onProgress = const OnProgressEntity(
      title: '',
      description: '',
      dateLabel: '',
      projectCount: 0,
      taskCount: 0,
      progress: 0,
    ),
    this.todayTasks = const [],
    this.allTasks = const [],
    this.goals = const [],
    this.errorMessage = '',
  });

  final TasksHomeStatus status;
  final UserEntity user;
  final int pendingTaskCount;
  final List<CategoryTabEntity> categories;
  final int categoryIndex;
  final OnProgressEntity onProgress;
  final List<TaskTodayEntity> todayTasks;
  final List<TaskEntity> allTasks;
  final List<GoalEntity> goals;
  final String errorMessage;

  bool get isLoading => status == TasksHomeStatus.loading;
  bool get isSuccess => status == TasksHomeStatus.success;
  bool get isError => status == TasksHomeStatus.error;

  String get greeting => 'Hey, ${user.displayFirstName}!';

  String get pendingSubtitle {
    if (pendingTaskCount == 0) return 'You have no pending tasks';
    if (pendingTaskCount == 1) return 'There is 1 task waiting for you';
    return 'There are $pendingTaskCount tasks waiting for you';
  }

  List<String> get categoryLabels =>
      categories.map((c) => c.displayLabel).toList(growable: false);

  TasksHomeState copyWith({
    TasksHomeStatus? status,
    UserEntity? user,
    int? pendingTaskCount,
    List<CategoryTabEntity>? categories,
    int? categoryIndex,
    OnProgressEntity? onProgress,
    List<TaskTodayEntity>? todayTasks,
    List<TaskEntity>? allTasks,
    List<GoalEntity>? goals,
    String? errorMessage,
  }) {
    return TasksHomeState(
      status: status ?? this.status,
      user: user ?? this.user,
      pendingTaskCount: pendingTaskCount ?? this.pendingTaskCount,
      categories: categories ?? this.categories,
      categoryIndex: categoryIndex ?? this.categoryIndex,
      onProgress: onProgress ?? this.onProgress,
      todayTasks: todayTasks ?? this.todayTasks,
      allTasks: allTasks ?? this.allTasks,
      goals: goals ?? this.goals,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        pendingTaskCount,
        categories,
        categoryIndex,
        onProgress,
        todayTasks,
        allTasks,
        goals,
        errorMessage,
      ];
}

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/filter_tasks_for_category_use_case.dart';
import '../../domain/usecases/load_tasks_home_use_case.dart';
import 'tasks_home_state.dart';

class TasksHomeCubit extends Cubit<TasksHomeState> {
  TasksHomeCubit({
    required LoadTasksHomeUseCase loadTasksHomeUseCase,
    required FilterTasksForCategoryUseCase filterTasksForCategoryUseCase,
  })  : _loadTasksHomeUseCase = loadTasksHomeUseCase,
        _filterTasksForCategoryUseCase = filterTasksForCategoryUseCase,
        super(const TasksHomeState());

  final LoadTasksHomeUseCase _loadTasksHomeUseCase;
  final FilterTasksForCategoryUseCase _filterTasksForCategoryUseCase;

  Future<void> load() async {
    emit(state.copyWith(status: TasksHomeStatus.loading, errorMessage: ''));
    try {
      final data = await _loadTasksHomeUseCase();
      emit(
        state.copyWith(
          status: TasksHomeStatus.success,
          user: data.user,
          pendingTaskCount: data.pendingTaskCount,
          categories: data.categories,
          categoryIndex: 0,
          onProgress: data.onProgress,
          todayTasks: data.todayTasks,
          allTasks: data.allTasks,
          goals: data.goals,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TasksHomeStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void setCategory(int index) {
    if (index < 0 || index >= state.categories.length) return;
    if (index == state.categoryIndex) return;

    final category = state.categories[index];
    final todayTasks = _filterTasksForCategoryUseCase(
      tasks: state.allTasks,
      category: category,
    );

    emit(
      state.copyWith(
        categoryIndex: index,
        todayTasks: todayTasks,
      ),
    );
  }
}

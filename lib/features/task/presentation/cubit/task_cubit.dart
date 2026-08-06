import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/create_task_use_case.dart';
import '../../domain/usecases/delete_task_use_case.dart';
import '../../domain/usecases/get_task_by_goal.dart';
import '../../domain/usecases/get_tasks_use_case.dart';
import '../../domain/usecases/toggle_task_completion_use_case.dart';
import '../../domain/usecases/update_task_use_case.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  TaskCubit({
    required GetTasksUseCase getTasksUseCase,
    required CreateTaskUseCase createTaskUseCase,
    required UpdateTaskUseCase updateTaskUseCase,
    required DeleteTaskUseCase deleteTaskUseCase,
    required ToggleTaskCompletionUseCase toggleTaskCompletionUseCase,
    required GetTasksByGoalUseCase getTasksByGoalUseCase,
  })  : _getTasksUseCase = getTasksUseCase,
        _createTaskUseCase = createTaskUseCase,
        _updateTaskUseCase = updateTaskUseCase,
        _deleteTaskUseCase = deleteTaskUseCase,
        _toggleTaskCompletionUseCase = toggleTaskCompletionUseCase,
        _getTasksByGoalUseCase = getTasksByGoalUseCase,
        super(const TaskState());

  final GetTasksUseCase _getTasksUseCase;
  final CreateTaskUseCase _createTaskUseCase;
  final UpdateTaskUseCase _updateTaskUseCase;
  final DeleteTaskUseCase _deleteTaskUseCase;
  final ToggleTaskCompletionUseCase _toggleTaskCompletionUseCase;
  final GetTasksByGoalUseCase _getTasksByGoalUseCase;

  Future<void> loadTasks() async {
    emit(state.copyWith(status: TaskStatus.loading, errorMessage: '', clearActiveGoalId: true));
    try {
      final tasks = await _getTasksUseCase();
      emit(state.copyWith(status: TaskStatus.success, tasks: tasks));
    } catch (e) {
      emit(state.copyWith(status: TaskStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> loadGoalTasks(int goalId) async {
    emit(
      state.copyWith(
        status: TaskStatus.loading,
        errorMessage: '',
        activeGoalId: goalId,
      ),
    );

    try {
      final tasks = await _getTasksByGoalUseCase(goalId);
      emit(
        state.copyWith(
          status: TaskStatus.success,
          tasks: tasks,
          activeGoalId: goalId,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: TaskStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> createTask({
    required String title,
    String? description,
    int? goalId,
    required int priorityId,
    DateTime? dueDate,
  }) async {
    emit(state.copyWith(status: TaskStatus.loading, errorMessage: ''));
    try {
      await _createTaskUseCase(
        title: title,
        description: description,
        goalId: goalId,
        priorityId: priorityId,
        dueDate: dueDate,
      );
      await _refreshTasks(goalId: goalId ?? state.activeGoalId);
    } catch (e) {
      emit(state.copyWith(status: TaskStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> updateTask(
    int id, {
    String? title,
    String? description,
    int? goalId,
    Object? dueDate,
    int? refreshGoalId,
  }) async {
    emit(state.copyWith(status: TaskStatus.loading, errorMessage: ''));
    try {
      await _updateTaskUseCase(
        id,
        title: title,
        description: description,
        goalId: goalId,
        dueDate: dueDate,
      );
      await _refreshTasks(goalId: refreshGoalId ?? state.activeGoalId);
    } catch (e) {
      emit(state.copyWith(status: TaskStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> deleteTask(
    int id, {
    int? refreshGoalId,
  }) async {
    emit(state.copyWith(status: TaskStatus.loading, errorMessage: ''));
    try {
      await _deleteTaskUseCase(id);
      await _refreshTasks(goalId: refreshGoalId ?? state.activeGoalId);
    } catch (e) {
      emit(state.copyWith(status: TaskStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> toggleTaskCompletion(int id) async {
    try {
      final updated = await _toggleTaskCompletionUseCase(id);
      emit(
        state.copyWith(
          tasks: _replaceTask(state.tasks, updated),
          status: TaskStatus.success,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: TaskStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _refreshTasks({int? goalId}) async {
    if (goalId != null) {
      await loadGoalTasks(goalId);
    } else {
      await loadTasks();
    }
  }

  List<TaskEntity> _replaceTask(List<TaskEntity> tasks, TaskEntity updated) {
    return tasks
        .map((task) => task.id == updated.id ? updated : task)
        .toList(growable: false);
  }
}


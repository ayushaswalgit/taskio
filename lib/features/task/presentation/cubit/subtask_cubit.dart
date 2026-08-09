import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/add_subtask_use_case.dart';
import '../../domain/usecases/delete_subtask_use_case.dart';
import '../../domain/usecases/get_subtasks_for_task_use_case.dart';
import '../../domain/usecases/toggle_subtask_completion_use_case.dart';
import 'subtask_state.dart';

class SubtaskCubit extends Cubit<SubtaskState> {
  final GetSubtasksForTaskUseCase _getSubtasksForTaskUseCase;
  final AddSubtaskUseCase _addSubtaskUseCase;
  final ToggleSubtaskCompletionUseCase _toggleSubtaskCompletionUseCase;
  final DeleteSubtaskUseCase _deleteSubtaskUseCase;

  SubtaskCubit({
    required GetSubtasksForTaskUseCase getSubtasksForTaskUseCase,
    required AddSubtaskUseCase addSubtaskUseCase,
    required ToggleSubtaskCompletionUseCase toggleSubtaskCompletionUseCase,
    required DeleteSubtaskUseCase deleteSubtaskUseCase,
  })  : _getSubtasksForTaskUseCase = getSubtasksForTaskUseCase,
        _addSubtaskUseCase = addSubtaskUseCase,
        _toggleSubtaskCompletionUseCase = toggleSubtaskCompletionUseCase,
        _deleteSubtaskUseCase = deleteSubtaskUseCase,
        super(SubtaskInitial());

  Future<void> loadSubtasks(int taskId) async {
    emit(SubtaskLoading());
    try {
      final subtasks = await _getSubtasksForTaskUseCase(taskId);
      emit(SubtaskLoaded(subtasks: subtasks, taskId: taskId));
    } catch (e) {
      emit(SubtaskError(e.toString()));
    }
  }

  Future<void> addSubtask({
    required int taskId,
    required String title,
    String? taskClientUuid,
  }) async {
    if (title.trim().isEmpty) return;
    try {
      await _addSubtaskUseCase(
        taskId: taskId,
        title: title.trim(),
        taskClientUuid: taskClientUuid,
      );
      await loadSubtasks(taskId);
    } catch (e) {
      emit(SubtaskError(e.toString()));
    }
  }

  Future<void> toggleSubtaskCompletion(int subtaskId, int taskId) async {
    try {
      await _toggleSubtaskCompletionUseCase(subtaskId);
      await loadSubtasks(taskId);
    } catch (e) {
      emit(SubtaskError(e.toString()));
    }
  }

  Future<void> deleteSubtask(int subtaskId, int taskId) async {
    try {
      await _deleteSubtaskUseCase(subtaskId);
      await loadSubtasks(taskId);
    } catch (e) {
      emit(SubtaskError(e.toString()));
    }
  }
}

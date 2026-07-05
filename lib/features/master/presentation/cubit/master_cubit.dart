import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_priorities_use_case.dart';
import '../../domain/usecases/get_task_statuses_use_case.dart';
import 'master_state.dart';

class MasterCubit extends Cubit<MasterState> {
  MasterCubit({
    required GetPrioritiesUseCase getPrioritiesUseCase,
    required GetTaskStatusesUseCase getTaskStatusesUseCase,
  })  : _getPrioritiesUseCase = getPrioritiesUseCase,
        _getTaskStatusesUseCase = getTaskStatusesUseCase,
        super(const MasterState());

  final GetPrioritiesUseCase _getPrioritiesUseCase;
  final GetTaskStatusesUseCase _getTaskStatusesUseCase;

  Future<void> loadMasters() async {
    if (state.priorities.isNotEmpty &&
        state.taskStatuses.isNotEmpty) {
      return;
    }

    emit(state.copyWith(status: MasterStatus.loading));

    try {
      final priorities = await _getPrioritiesUseCase();
      final taskStatuses = await _getTaskStatusesUseCase();

      emit(
        state.copyWith(
          status: MasterStatus.success,
          priorities: priorities,
          taskStatuses: taskStatuses,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: MasterStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
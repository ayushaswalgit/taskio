import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../goal/domain/entities/goal_entity.dart';
import '../../../goal/domain/repositories/goal_repository.dart';
import '../../../task/domain/entities/task_entity.dart';
import '../../../task/domain/repositories/task_repository.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final GoalRepository goalRepository;
  final TaskRepository taskRepository;

  SearchCubit({
    required this.goalRepository,
    required this.taskRepository,
  }) : super(const SearchState());

  Future<void> loadData() async {
    emit(state.copyWith(status: SearchStatus.loading));
    try {
      final goals = await goalRepository.getGoals();
      final tasks = await taskRepository.getTasks();
      emit(state.copyWith(
        status: SearchStatus.success,
        allGoals: goals,
        allTasks: tasks,
        filteredGoals: state.isSearching ? _filterGoals(goals, state.query) : const [],
        filteredTasks: state.isSearching ? _filterTasks(tasks, state.query) : const [],
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SearchStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  void onQueryChanged(String query) {
    if (query.trim().isEmpty) {
      emit(state.copyWith(
        query: '',
        filteredGoals: const [],
        filteredTasks: const [],
      ));
      return;
    }

    final trimmedQuery = query.trim();
    final filteredGoals = _filterGoals(state.allGoals, trimmedQuery);
    final filteredTasks = _filterTasks(state.allTasks, trimmedQuery);

    emit(state.copyWith(
      query: query,
      filteredGoals: filteredGoals,
      filteredTasks: filteredTasks,
    ));
  }

  void clearSearch() {
    emit(state.copyWith(
      query: '',
      filteredGoals: const [],
      filteredTasks: const [],
    ));
  }

  List<GoalEntity> _filterGoals(List<GoalEntity> goals, String q) {
    final lowerQ = q.toLowerCase();
    return goals.where((g) {
      final titleMatch = g.title.toLowerCase().contains(lowerQ);
      final descMatch = g.description.toLowerCase().contains(lowerQ);
      return titleMatch || descMatch;
    }).toList();
  }

  List<TaskEntity> _filterTasks(List<TaskEntity> tasks, String q) {
    final lowerQ = q.toLowerCase();
    return tasks.where((t) {
      final titleMatch = t.title.toLowerCase().contains(lowerQ);
      final descMatch = t.description.toLowerCase().contains(lowerQ);
      final goalMatch = t.goalName != null && t.goalName!.toLowerCase().contains(lowerQ);
      final priorityMatch = t.priorityName != null && t.priorityName!.toLowerCase().contains(lowerQ);
      return titleMatch || descMatch || goalMatch || priorityMatch;
    }).toList();
  }
}

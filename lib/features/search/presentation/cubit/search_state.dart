import 'package:equatable/equatable.dart';
import '../../../goal/domain/entities/goal_entity.dart';
import '../../../task/domain/entities/task_entity.dart';

enum SearchStatus { initial, loading, success, failure }

class SearchState extends Equatable {
  final SearchStatus status;
  final String query;
  final List<GoalEntity> allGoals;
  final List<TaskEntity> allTasks;
  final List<GoalEntity> filteredGoals;
  final List<TaskEntity> filteredTasks;
  final String? errorMessage;

  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.allGoals = const [],
    this.allTasks = const [],
    this.filteredGoals = const [],
    this.filteredTasks = const [],
    this.errorMessage,
  });

  bool get isSearching => query.trim().isNotEmpty;
  bool get hasResults => filteredGoals.isNotEmpty || filteredTasks.isNotEmpty;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<GoalEntity>? allGoals,
    List<TaskEntity>? allTasks,
    List<GoalEntity>? filteredGoals,
    List<TaskEntity>? filteredTasks,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      allGoals: allGoals ?? this.allGoals,
      allTasks: allTasks ?? this.allTasks,
      filteredGoals: filteredGoals ?? this.filteredGoals,
      filteredTasks: filteredTasks ?? this.filteredTasks,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        query,
        allGoals,
        allTasks,
        filteredGoals,
        filteredTasks,
        errorMessage,
      ];
}

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/goal_entity.dart';
import '../../domain/usecases/create_goal_use_case.dart';
import '../../domain/usecases/delete_goal_use_case.dart';
import '../../domain/usecases/get_goal_by_id_use_case.dart';
import '../../domain/usecases/get_goals_use_case.dart';
import '../../domain/usecases/toggle_goal_completion_use_case.dart';
import '../../domain/usecases/update_goal_use_case.dart';
import 'goal_state.dart';

class GoalCubit extends Cubit<GoalState> {
  GoalCubit({
    required GetGoalsUseCase getGoalsUseCase,
    required GetGoalByIdUseCase getGoalByIdUseCase,
    required CreateGoalUseCase createGoalUseCase,
    required UpdateGoalUseCase updateGoalUseCase,
    required DeleteGoalUseCase deleteGoalUseCase,
    required ToggleGoalCompletionUseCase toggleGoalCompletionUseCase,
  })  : _getGoalsUseCase = getGoalsUseCase,
        _getGoalByIdUseCase = getGoalByIdUseCase,
        _createGoalUseCase = createGoalUseCase,
        _updateGoalUseCase = updateGoalUseCase,
        _deleteGoalUseCase = deleteGoalUseCase,
        _toggleGoalCompletionUseCase = toggleGoalCompletionUseCase,
        super(const GoalState());

  final GetGoalsUseCase _getGoalsUseCase;
  final GetGoalByIdUseCase _getGoalByIdUseCase;
  final CreateGoalUseCase _createGoalUseCase;
  final UpdateGoalUseCase _updateGoalUseCase;
  final DeleteGoalUseCase _deleteGoalUseCase;
  final ToggleGoalCompletionUseCase _toggleGoalCompletionUseCase;

  Future<void> loadGoals() async {
    emit(state.copyWith(status: GoalStatus.loading, errorMessage: ''));
    try {
      final goals = await _getGoalsUseCase();
      emit(state.copyWith(status: GoalStatus.success, goals: goals));
    } catch (e) {
      emit(state.copyWith(status: GoalStatus.error, errorMessage: e.toString()));
    }
  }

  Future<GoalEntity> fetchGoalById(int id) async {
    return _getGoalByIdUseCase(id);
  }

  Future<void> createGoal({
    required String title,
    String? description,
    required String color,
  }) async {
    emit(state.copyWith(status: GoalStatus.loading, errorMessage: ''));
    try {
      final goal = await _createGoalUseCase(
        title: title,
        description: description,
        color: color,
      );

      emit(
        state.copyWith(
          status: GoalStatus.success,
          createdGoal: goal,
          goals: [...state.goals, goal],
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: GoalStatus.error, errorMessage: e.toString()));
    }
  }

  Future<GoalEntity> updateGoal(
    int id, {
    String? title,
    String? description,
  }) async {
    emit(state.copyWith(status: GoalStatus.loading, errorMessage: ''));
    try {
      final updated = await _updateGoalUseCase(id, title: title, description: description);
      emit(
        state.copyWith(
          status: GoalStatus.success,
          goals: _replaceGoal(state.goals, updated),
        ),
      );
      return updated;
    } catch (e) {
      emit(state.copyWith(status: GoalStatus.error, errorMessage: e.toString()));
      rethrow;
    }
  }

  Future<void> deleteGoal(int id) async {
    emit(state.copyWith(status: GoalStatus.loading, errorMessage: ''));
    try {
      await _deleteGoalUseCase(id);
      final remainingGoals = state.goals.where((goal) => goal.id != id).toList(growable: false);
      emit(state.copyWith(status: GoalStatus.success, goals: remainingGoals));
    } catch (e) {
      emit(state.copyWith(status: GoalStatus.error, errorMessage: e.toString()));
      rethrow;
    }
  }

  Future<void> toggleGoalCompletion(int id) async {
    try {
      final updated = await _toggleGoalCompletionUseCase(id);
      emit(
        state.copyWith(
          goals: _replaceGoal(state.goals, updated),
          status: GoalStatus.success,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: GoalStatus.error, errorMessage: e.toString()));
    }
  }

  List<GoalEntity> _replaceGoal(List<GoalEntity> goals, GoalEntity updated) {
    return goals
        .map((goal) => goal.id == updated.id ? updated : goal)
        .toList(growable: false);
  }
}

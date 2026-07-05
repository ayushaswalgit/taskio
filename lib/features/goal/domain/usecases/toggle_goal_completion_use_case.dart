import '../entities/goal_entity.dart';
import '../repositories/goal_repository.dart';

class ToggleGoalCompletionUseCase {
  const ToggleGoalCompletionUseCase(this._repository);

  final GoalRepository _repository;

  Future<GoalEntity> call(int id) {
    return _repository.toggleGoalCompletion(id);
  }
}

import '../entities/goal_entity.dart';
import '../repositories/goal_repository.dart';

class UpdateGoalUseCase {
  const UpdateGoalUseCase(this._repository);

  final GoalRepository _repository;

  Future<GoalEntity> call(
    int id, {
    String? title,
    String? description,
  }) {
    return _repository.updateGoal(id, title: title, description: description);
  }
}

import '../entities/goal_entity.dart';
import '../repositories/goal_repository.dart';

class CreateGoalUseCase {
  const CreateGoalUseCase(this._repository);

  final GoalRepository _repository;

  Future<GoalEntity> call({
    required String title,
    String? description,
    required String color,
  }) {
    return _repository.createGoal(title: title, description: description,color: color);
  }
}

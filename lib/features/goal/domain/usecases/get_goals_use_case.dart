import '../entities/goal_entity.dart';
import '../repositories/goal_repository.dart';

class GetGoalsUseCase {
  const GetGoalsUseCase(this._repository);

  final GoalRepository _repository;

  Future<List<GoalEntity>> call() {
    return _repository.getGoals();
  }
}

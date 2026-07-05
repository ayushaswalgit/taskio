import '../entities/goal_entity.dart';
import '../repositories/goal_repository.dart';

class GetGoalByIdUseCase {
  const GetGoalByIdUseCase(this._repository);

  final GoalRepository _repository;

  Future<GoalEntity> call(int id) {
    return _repository.getGoalById(id);
  }
}

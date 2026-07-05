import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class GetTasksByGoalUseCase {
  const GetTasksByGoalUseCase(this._repository);

  final TaskRepository _repository;

  Future<List<TaskEntity>> call(int goalId) {
    return _repository.getTasksByGoal(goalId);
  }
}

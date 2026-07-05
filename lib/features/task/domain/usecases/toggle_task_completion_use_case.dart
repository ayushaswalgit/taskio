import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class ToggleTaskCompletionUseCase {
  const ToggleTaskCompletionUseCase(this._repository);

  final TaskRepository _repository;

  Future<TaskEntity> call(int id) {
    return _repository.toggleTaskCompletion(id);
  }
}

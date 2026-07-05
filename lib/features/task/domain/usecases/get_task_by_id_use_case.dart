import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class GetTaskByIdUseCase {
  const GetTaskByIdUseCase(this._repository);

  final TaskRepository _repository;

  Future<TaskEntity> call(int id) {
    return _repository.getTaskById(id);
  }
}

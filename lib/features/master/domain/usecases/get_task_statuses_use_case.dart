import '../entities/task_status_entity.dart';
import '../repositories/master_repository.dart';

class GetTaskStatusesUseCase {
  const GetTaskStatusesUseCase(this._repository);

  final MasterRepository _repository;

  Future<List<TaskStatusEntity>> call() {
    return _repository.getTaskStatuses();
  }
}
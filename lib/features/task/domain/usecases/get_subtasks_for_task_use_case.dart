import '../entities/subtask_entity.dart';
import '../repositories/subtask_repository.dart';

class GetSubtasksForTaskUseCase {
  final SubtaskRepository repository;

  GetSubtasksForTaskUseCase(this.repository);

  Future<List<SubtaskEntity>> call(int taskId) {
    return repository.getSubtasksForTask(taskId);
  }
}

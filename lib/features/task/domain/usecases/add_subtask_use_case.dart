import '../entities/subtask_entity.dart';
import '../repositories/subtask_repository.dart';

class AddSubtaskUseCase {
  final SubtaskRepository repository;

  AddSubtaskUseCase(this.repository);

  Future<SubtaskEntity> call({
    required int taskId,
    required String title,
    String? taskClientUuid,
  }) {
    return repository.addSubtask(
      taskId: taskId,
      title: title,
      taskClientUuid: taskClientUuid,
    );
  }
}

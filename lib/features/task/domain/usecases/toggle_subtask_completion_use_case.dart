import '../entities/subtask_entity.dart';
import '../repositories/subtask_repository.dart';

class ToggleSubtaskCompletionUseCase {
  final SubtaskRepository repository;

  ToggleSubtaskCompletionUseCase(this.repository);

  Future<SubtaskEntity> call(int id) {
    return repository.toggleSubtaskCompletion(id);
  }
}

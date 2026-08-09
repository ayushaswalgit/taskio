import '../repositories/subtask_repository.dart';

class DeleteSubtaskUseCase {
  final SubtaskRepository repository;

  DeleteSubtaskUseCase(this.repository);

  Future<void> call(int id) {
    return repository.deleteSubtask(id);
  }
}

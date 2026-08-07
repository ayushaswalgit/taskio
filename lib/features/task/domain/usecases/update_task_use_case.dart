import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class UpdateTaskUseCase {
  const UpdateTaskUseCase(this._repository);

  final TaskRepository _repository;

  Future<TaskEntity> call(
    int id, {
    String? title,
    String? description,
    int? goalId,
    Object? dueDate,
    String? recurrenceType,
  }) {
    return _repository.updateTask(
      id,
      title: title,
      description: description,
      goalId: goalId,
      dueDate: dueDate,
      recurrenceType: recurrenceType,
    );
  }
}

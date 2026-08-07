import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class CreateTaskUseCase {
  const CreateTaskUseCase(this._repository);

  final TaskRepository _repository;

  Future<TaskEntity> call({
    required String title,
    String? description,
    int? goalId,
    required int priorityId,
    DateTime? dueDate,
    String? recurrenceType,
  }) {
    return _repository.createTask(
      title: title,
      description: description,
      goalId: goalId,
      priorityId: priorityId,
      dueDate: dueDate,
      recurrenceType: recurrenceType,
    );
  }
}

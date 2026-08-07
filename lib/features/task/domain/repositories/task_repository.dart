import '../entities/task_entity.dart';

abstract class TaskRepository {
  Future<TaskEntity> createTask({
    required String title,
    String? description,
    int? goalId,
    required int priorityId,
    DateTime? dueDate,
    String? recurrenceType,
  });

  Future<List<TaskEntity>> getTasks();

  Future<List<TaskEntity>> getTasksByGoal(int goalId);

  Future<TaskEntity> getTaskById(int id);

  Future<TaskEntity> updateTask(
    int id, {
    String? title,
    String? description,
    int? goalId,
    Object? dueDate,
    String? recurrenceType,
  });

  Future<void> deleteTask(int id);

  Future<TaskEntity> toggleTaskCompletion(int id);
}

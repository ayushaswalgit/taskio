import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasource/task_local_data_source.dart';

class TaskLocalRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource _localDataSource;

  TaskLocalRepositoryImpl({required TaskLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<TaskEntity> createTask({
    required String title,
    String? description,
    int? goalId,
    required int priorityId,
    DateTime? dueDate,
    String? recurrenceType,
  }) async {
    final model = await _localDataSource.createTask(
      title: title,
      description: description,
      goalId: goalId,
      priorityId: priorityId,
      dueDate: dueDate,
      recurrenceType: recurrenceType,
    );
    return model.toEntity();
  }

  @override
  Future<List<TaskEntity>> getTasks() async {
    final models = _localDataSource.getTasks();
    return models.map((m) => m.toEntity()).toList(growable: false);
  }

  @override
  Future<List<TaskEntity>> getTasksByGoal(int goalId) async {
    final models = _localDataSource.getTasksByGoalId(goalId);
    return models.map((m) => m.toEntity()).toList(growable: false);
  }

  @override
  Future<TaskEntity> getTaskById(int id) async {
    final model = _localDataSource.getTaskById(id);
    if (model == null) {
      throw Exception('Task not found');
    }
    return model.toEntity();
  }

  @override
  Future<TaskEntity> updateTask(
    int id, {
    String? title,
    String? description,
    int? goalId,
    Object? dueDate,
    String? recurrenceType,
  }) async {
    final model = await _localDataSource.updateTask(
      id,
      title: title,
      description: description,
      goalId: goalId,
      dueDate: dueDate,
      recurrenceType: recurrenceType,
    );
    return model.toEntity();
  }

  @override
  Future<void> deleteTask(int id) async {
    await _localDataSource.deleteTask(id);
  }

  @override
  Future<TaskEntity> toggleTaskCompletion(int id) async {
    final model = await _localDataSource.toggleTaskCompletion(id);
    return model.toEntity();
  }
}

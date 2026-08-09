import '../../domain/entities/subtask_entity.dart';
import '../../domain/repositories/subtask_repository.dart';
import '../datasource/subtask_local_data_source.dart';
import '../datasource/subtask_remote_data_source.dart';

class SubtaskRepositoryImpl implements SubtaskRepository {
  final SubtaskLocalDataSource localDataSource;
  final SubtaskRemoteDataSource? remoteDataSource;

  SubtaskRepositoryImpl({
    required this.localDataSource,
    this.remoteDataSource,
  });

  @override
  Future<List<SubtaskEntity>> getSubtasksForTask(int taskId) async {
    final models = localDataSource.getSubtasksForTask(taskId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<SubtaskEntity> addSubtask({
    required int taskId,
    required String title,
    String? taskClientUuid,
  }) async {
    final model = await localDataSource.addSubtask(
      taskId: taskId,
      title: title,
      taskClientUuid: taskClientUuid,
    );
    return model.toEntity();
  }

  @override
  Future<SubtaskEntity> toggleSubtaskCompletion(int id) async {
    final model = await localDataSource.toggleSubtaskCompletion(id);
    return model.toEntity();
  }

  @override
  Future<void> deleteSubtask(int id) async {
    await localDataSource.deleteSubtask(id);
  }

  @override
  Future<void> resetSubtasksForTask(int taskId) async {
    await localDataSource.resetSubtasksForTask(taskId);
  }
}

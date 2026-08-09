import '../entities/subtask_entity.dart';

abstract class SubtaskRepository {
  Future<List<SubtaskEntity>> getSubtasksForTask(int taskId);
  Future<SubtaskEntity> addSubtask({
    required int taskId,
    required String title,
    String? taskClientUuid,
  });
  Future<SubtaskEntity> toggleSubtaskCompletion(int id);
  Future<void> deleteSubtask(int id);
  Future<void> resetSubtasksForTask(int taskId);
}

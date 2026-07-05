import '../entities/priority_entity.dart';
import '../entities/task_status_entity.dart';

abstract class MasterRepository {
  Future<List<PriorityEntity>> getPriorities();

  Future<List<TaskStatusEntity>> getTaskStatuses();
}
import '../../domain/entities/priority_entity.dart';
import '../../domain/entities/task_status_entity.dart';
import '../../domain/repositories/master_repository.dart';
import '../datasource/master_remote_data_source.dart';
import '../models/priority_model.dart';
import '../models/task_status_model.dart';

class MasterRepositoryImpl implements MasterRepository {
  MasterRepositoryImpl({
    required MasterRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final MasterRemoteDataSource _remoteDataSource;

  @override
  Future<List<PriorityEntity>> getPriorities() async {
    final response = await _remoteDataSource.getPriorities();

    return response
        .map((e) => PriorityModel.fromJson(e).toEntity())
        .toList();
  }

  @override
  Future<List<TaskStatusEntity>> getTaskStatuses() async {
    final response = await _remoteDataSource.getTaskStatuses();

    return response
        .map((e) => TaskStatusModel.fromJson(e).toEntity())
        .toList();
  }
}
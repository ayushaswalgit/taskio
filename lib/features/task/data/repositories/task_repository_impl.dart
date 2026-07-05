import 'package:dio/dio.dart';

import '../../../../core/utils/dio_exception_mapper.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasource/task_remote_data_source.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl({required TaskRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final TaskRemoteDataSource _remoteDataSource;

  @override
  Future<TaskEntity> createTask({
    required String title,
    String? description,
    int? goalId,
    required int priorityId,
  }) async {
    try {
      final raw = await _remoteDataSource.createTask(
        priorityId: priorityId,
        title: title,
        description: description,
        goalId: goalId,
      );
      return TaskModel.fromJson(raw).toEntity();
    } on DioException catch (e) {
      throw Exception(DioExceptionMapper.map(e, badResponseMessage: 'Failed to create task.'));
    }
  }

  @override
  Future<List<TaskEntity>> getTasksByGoal(int goalId) async {
    try {
      final response = await _remoteDataSource.getTasksByGoal(goalId);
      return response
          .map((e) => TaskModel.fromJson(e).toEntity())
          .toList(growable: false);
    } on DioException catch (e) {
      throw Exception(
        DioExceptionMapper.map(e, badResponseMessage: 'Failed to fetch goal tasks.'),
      );
    }
  }

  @override
  Future<List<TaskEntity>> getTasks() async {
    try {
      final rawTasks = await _remoteDataSource.getTasks();
      return rawTasks
          .map(TaskModel.fromJson)
          .map((model) => model.toEntity())
          .toList(growable: false);
    } on DioException catch (e) {
      throw Exception(DioExceptionMapper.map(e, badResponseMessage: 'Failed to fetch tasks.'));
    }
  }

  @override
  Future<TaskEntity> getTaskById(int id) async {
    try {
      final raw = await _remoteDataSource.getTaskById(id);
      return TaskModel.fromJson(raw).toEntity();
    } on DioException catch (e) {
      throw Exception(DioExceptionMapper.map(e, badResponseMessage: 'Failed to fetch task.'));
    }
  }

  @override
  Future<TaskEntity> updateTask(
    int id, {
    String? title,
    String? description,
    int? goalId,
  }) async {
    try {
      final raw = await _remoteDataSource.updateTask(
        id,
        title: title,
        description: description,
        goalId: goalId,
      );
      return TaskModel.fromJson(raw).toEntity();
    } on DioException catch (e) {
      throw Exception(DioExceptionMapper.map(e, badResponseMessage: 'Failed to update task.'));
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    try {
      await _remoteDataSource.deleteTask(id);
    } on DioException catch (e) {
      throw Exception(DioExceptionMapper.map(e, badResponseMessage: 'Failed to delete task.'));
    }
  }

  @override
  Future<TaskEntity> toggleTaskCompletion(int id) async {
    try {
      final raw = await _remoteDataSource.toggleTaskCompletion(id);
      return TaskModel.fromJson(raw).toEntity();
    } on DioException catch (e) {
      throw Exception(
        DioExceptionMapper.map(e, badResponseMessage: 'Failed to toggle task completion.'),
      );
    }
  }
}

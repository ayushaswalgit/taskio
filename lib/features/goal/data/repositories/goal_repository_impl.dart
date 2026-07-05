import 'package:dio/dio.dart';

import '../../../../core/utils/dio_exception_mapper.dart';
import '../../domain/entities/goal_entity.dart';
import '../../domain/repositories/goal_repository.dart';
import '../datasource/goal_remote_data_source.dart';
import '../models/goal_model.dart';

class GoalRepositoryImpl implements GoalRepository {
  GoalRepositoryImpl({required GoalRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final GoalRemoteDataSource _remoteDataSource;

  @override
  Future<GoalEntity> createGoal({
    required String title,
    String? description,
    required String color,
  }) async {
    try {
      final raw = await _remoteDataSource.createGoal(
        color: color,
        title: title,
        description: description,
      );
      return GoalModel.fromJson(raw).toEntity();
    } on DioException catch (e) {
      throw Exception(DioExceptionMapper.map(e, badResponseMessage: 'Failed to create goal.'));
    }
  }

  @override
  Future<List<GoalEntity>> getGoals() async {
    try {
      final rawGoals = await _remoteDataSource.getGoals();
      return rawGoals
          .map(GoalModel.fromJson)
          .map((model) => model.toEntity())
          .toList(growable: false);
    } on DioException catch (e) {
      throw Exception(DioExceptionMapper.map(e, badResponseMessage: 'Failed to fetch goals.'));
    }
  }

  @override
  Future<GoalEntity> getGoalById(int id) async {
    try {
      final raw = await _remoteDataSource.getGoalById(id);
      return GoalModel.fromJson(raw).toEntity();
    } on DioException catch (e) {
      throw Exception(DioExceptionMapper.map(e, badResponseMessage: 'Failed to fetch goal.'));
    }
  }

  @override
  Future<GoalEntity> updateGoal(
    int id, {
    String? title,
    String? description,
  }) async {
    try {
      final raw = await _remoteDataSource.updateGoal(
        id,
        title: title,
        description: description,
      );
      return GoalModel.fromJson(raw).toEntity();
    } on DioException catch (e) {
      throw Exception(DioExceptionMapper.map(e, badResponseMessage: 'Failed to update goal.'));
    }
  }

  @override
  Future<void> deleteGoal(int id) async {
    try {
      await _remoteDataSource.deleteGoal(id);
    } on DioException catch (e) {
      throw Exception(DioExceptionMapper.map(e, badResponseMessage: 'Failed to delete goal.'));
    }
  }

  @override
  Future<GoalEntity> toggleGoalCompletion(int id) async {
    try {
      final raw = await _remoteDataSource.toggleGoalCompletion(id);
      return GoalModel.fromJson(raw).toEntity();
    } on DioException catch (e) {
      throw Exception(
        DioExceptionMapper.map(e, badResponseMessage: 'Failed to toggle goal completion.'),
      );
    }
  }
}

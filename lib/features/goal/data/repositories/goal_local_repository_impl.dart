import '../../domain/entities/goal_entity.dart';
import '../../domain/repositories/goal_repository.dart';
import '../datasource/goal_local_data_source.dart';

class GoalLocalRepositoryImpl implements GoalRepository {
  final GoalLocalDataSource _localDataSource;

  GoalLocalRepositoryImpl({required GoalLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<GoalEntity> createGoal({
    required String title,
    String? description,
    required String color,
  }) async {
    final model = await _localDataSource.createGoal(
      title: title,
      description: description,
      color: color,
    );
    return model.toEntity();
  }

  @override
  Future<List<GoalEntity>> getGoals() async {
    final models = _localDataSource.getGoals();
    return models.map((m) => m.toEntity()).toList(growable: false);
  }

  @override
  Future<GoalEntity> getGoalById(int id) async {
    final model = _localDataSource.getGoalById(id);
    if (model == null) {
      throw Exception('Goal not found');
    }
    return model.toEntity();
  }

  @override
  Future<GoalEntity> updateGoal(
    int id, {
    String? title,
    String? description,
  }) async {
    final model = await _localDataSource.updateGoal(
      id,
      title: title,
      description: description,
    );
    return model.toEntity();
  }

  @override
  Future<void> deleteGoal(int id) async {
    await _localDataSource.deleteGoal(id);
  }

  @override
  Future<GoalEntity> toggleGoalCompletion(int id) async {
    final model = await _localDataSource.toggleGoalCompletion(id);
    return model.toEntity();
  }
}

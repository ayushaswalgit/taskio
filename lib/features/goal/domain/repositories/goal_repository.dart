import '../entities/goal_entity.dart';

abstract class GoalRepository {
  Future<GoalEntity> createGoal({
    required String title,
    String? description,
    required String color,
  });

  Future<List<GoalEntity>> getGoals();

  Future<GoalEntity> getGoalById(int id);

  Future<GoalEntity> updateGoal(
    int id, {
    String? title,
    String? description,
  });

  Future<void> deleteGoal(int id);

  Future<GoalEntity> toggleGoalCompletion(int id);
}

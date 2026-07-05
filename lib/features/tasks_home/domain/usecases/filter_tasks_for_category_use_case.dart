import '../../../task/domain/entities/task_entity.dart';
import '../entities/category_tab_entity.dart';
import '../entities/task_today_entity.dart';

/// Re-filters tasks when the user changes category — no network/Hive round-trip.
class FilterTasksForCategoryUseCase {
  const FilterTasksForCategoryUseCase();

  List<TaskTodayEntity> call({
    required List<TaskEntity> tasks,
    required CategoryTabEntity category,
  }) {
    final filtered = _filter(tasks, category);
    return filtered
        .take(8)
        .map(
          (t) => TaskTodayEntity(
            id: t.id,
            title: t.title,
            dateLabel: _todayLabel(),
            timeLabel: t.description.isNotEmpty
                ? t.description
                : (t.isCompleted ? 'Completed' : 'Pending'),
            isCompleted: t.isCompleted,
          ),
        )
        .toList(growable: false);
  }

  List<TaskEntity> _filter(List<TaskEntity> tasks, CategoryTabEntity category) {
    if (category.goalId != null) {
      return tasks.where((t) => t.goalId == category.goalId).toList();
    }
    if (category.label == 'All') return tasks;

    const fallback = ['All', 'Workspace', 'Portfolio', 'Personal', 'Focus'];
    final index = fallback.indexOf(category.label);
    if (index <= 0) return tasks;
    return tasks.where((t) => t.id.hashCode % 4 == (index - 1)).toList();
  }

  String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${now.day} ${months[now.month - 1]}, ${now.year}';
  }
}

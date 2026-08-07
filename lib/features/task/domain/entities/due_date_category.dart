import 'task_entity.dart';

enum DueDateCategory {
  today,
  upcoming,
  overdue,
  completed,
  noDueDate,
}

extension TaskDueDateCategoryX on TaskEntity {
  DueDateCategory get dueDateCategory {
    // 1. Completed tasks NEVER shown as overdue or upcoming
    if (isCompleted) {
      return DueDateCategory.completed;
    }

    // 2. Tasks without due date
    if (dueDate == null) {
      return DueDateCategory.noDueDate;
    }

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    final due = dueDate!;

    // 3. Rule: Today when date(task.dueDate) == date(now)
    if (due.year == now.year && due.month == now.month && due.day == now.day) {
      return DueDateCategory.today;
    }

    // 4. Rule: Overdue when task.dueDate < now AND task.isCompleted == false
    if (due.isBefore(startOfToday)) {
      return DueDateCategory.overdue;
    }

    // 5. Rule: Upcoming when task.dueDate > endOfToday
    if (due.isAfter(endOfToday)) {
      return DueDateCategory.upcoming;
    }

    return DueDateCategory.today;
  }

  bool get isToday => dueDateCategory == DueDateCategory.today;
  bool get isUpcoming => dueDateCategory == DueDateCategory.upcoming;
  bool get isOverdue => dueDateCategory == DueDateCategory.overdue;
  bool get isNoDueDate => dueDateCategory == DueDateCategory.noDueDate;
}

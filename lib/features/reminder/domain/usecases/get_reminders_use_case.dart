import '../entities/reminder_entity.dart';
import '../repositories/reminder_repository.dart';

class GetRemindersUseCase {
  final ReminderRepository repository;

  GetRemindersUseCase(this.repository);

  Future<List<ReminderEntity>> call() {
    print("[REMINDER_DEBUG] 8. GetRemindersUseCase.call invoked");
    return repository.getReminders();
  }
}
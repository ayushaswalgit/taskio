import '../entities/reminder_entity.dart';
import '../repositories/reminder_repository.dart';

class AddReminderUseCase {
  final ReminderRepository repository;

  AddReminderUseCase(this.repository);

  Future<void> call(ReminderEntity reminder) {
    print("[REMINDER_DEBUG] 3. AddReminderUseCase.call invoked");
    return repository.addReminder(reminder);
  }
}
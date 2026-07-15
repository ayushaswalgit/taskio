import '../entities/reminder_entity.dart';
import '../repositories/reminder_repository.dart';

class UpdateReminderUseCase {
  final ReminderRepository repository;

  UpdateReminderUseCase(this.repository);

  Future<void> call(ReminderEntity reminder) {
    return repository.updateReminder(reminder);
  }
}
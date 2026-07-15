import '../entities/reminder_entity.dart';

abstract class ReminderRepository {
  Future<void> addReminder(ReminderEntity reminder);

  Future<List<ReminderEntity>> getReminders();

  Future<void> updateReminder(ReminderEntity reminder);

  Future<void> deleteReminder(int id);
}
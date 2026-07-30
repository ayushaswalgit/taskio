import '../../../../core/models/notification_model.dart';
import '../../../../core/services/notification_service.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasource/reminder_local_datasource.dart';
import '../models/reminder_model.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  final ReminderLocalDataSource _localDataSource;

  ReminderRepositoryImpl(this._localDataSource);

  @override
  Future<void> addReminder(ReminderEntity reminder) async {
    print("[REMINDER_DEBUG] 4. ReminderRepositoryImpl.addReminder invoked");
    final model = ReminderModel.fromEntity(reminder);
    print("[REMINDER_DEBUG] 4a. Mapped entity to model successfully: id=${model.id}, title=${model.title}");
    await _localDataSource.addReminder(model);
    print("[REMINDER_DEBUG] 4b. LocalDataSource.addReminder completed");

    await NotificationService.instance.schedule(
      NotificationModel(
        id: reminder.id,
        title: reminder.title,
        body: reminder.description.isNotEmpty
            ? reminder.description
            : reminder.title,
        scheduledDate: reminder.reminderTime,
      ),
    );
  }

  @override
  Future<List<ReminderEntity>> getReminders() async {
    print("[REMINDER_DEBUG] 9. ReminderRepositoryImpl.getReminders invoked");
    final reminders = await _localDataSource.getReminders();
    print("[REMINDER_DEBUG] 9a. LocalDataSource returned ${reminders.length} models");
    return reminders.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> updateReminder(ReminderEntity reminder) async {
    await _localDataSource.updateReminder(ReminderModel.fromEntity(reminder));
    await NotificationService.instance.schedule(
      NotificationModel(
        id: reminder.id,
        title: reminder.title,
        body: reminder.description.isNotEmpty
            ? reminder.description
            : reminder.title,
        scheduledDate: reminder.reminderTime,
      ),
    );
  }

  @override
  Future<void> deleteReminder(int id) async {
    await _localDataSource.deleteReminder(id);
    await NotificationService.instance.cancel(id);
  }
}

import 'package:hive/hive.dart';

import '../../domain/entities/reminder_entity.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasource/reminder_local_datasource.dart';
import '../models/reminder_model.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  final ReminderLocalDataSource _localDataSource;

  ReminderRepositoryImpl(this._localDataSource);

  @override
  Future<void> addReminder(ReminderEntity reminder) async {
    await _localDataSource.addReminder(ReminderModel.fromEntity(reminder));
  }

  @override
  Future<List<ReminderEntity>> getReminders() async {
    final reminders = await _localDataSource.getReminders();
    return reminders.map((e) => e.toEntity()).toList();
  }

  @override
  Future<void> updateReminder(ReminderEntity reminder) async {
    await _localDataSource.updateReminder(ReminderModel.fromEntity(reminder));

  }

  @override
  Future<void> deleteReminder(int id) async {
    await _localDataSource.deleteReminder(id);
  }
}

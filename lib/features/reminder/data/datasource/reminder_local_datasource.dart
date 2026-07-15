import 'package:hive/hive.dart';

import '../models/reminder_model.dart';

class ReminderLocalDataSource {
  final Box<ReminderModel> _box;

  ReminderLocalDataSource(this._box);

  Future<void> addReminder(ReminderModel reminder) async {
    await _box.put(reminder.id, reminder);
  }

  Future<List<ReminderModel>> getReminders() async {
    return _box.values.toList();
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    await _box.put(reminder.id, reminder);
  }

  Future<void> deleteReminder(int id) async {
    await _box.delete(id);
  }
}
import 'package:hive/hive.dart';

import '../models/reminder_model.dart';

class ReminderLocalDataSource {
  final Box<ReminderModel> _box;

  ReminderLocalDataSource(this._box);

  Future<void> addReminder(ReminderModel reminder) async {
    print("[REMINDER_DEBUG] 5. ReminderLocalDataSource.addReminder invoked");
    print("[REMINDER_DEBUG] 5a. Box info -> name: ${_box.name}, isOpen: ${_box.isOpen}, current length: ${_box.length}");
    await _box.put(reminder.id, reminder);
    print("[REMINDER_DEBUG] 5b. Hive.put completed successfully. New box length: ${_box.length}");
  }

  Future<List<ReminderModel>> getReminders() async {
    print("[REMINDER_DEBUG] 6. ReminderLocalDataSource.getReminders invoked");
    print("[REMINDER_DEBUG] 6a. Box info -> name: ${_box.name}, isOpen: ${_box.isOpen}, length: ${_box.length}");
    final list = _box.values.toList();
    print("[REMINDER_DEBUG] 6b. Fetched ${list.length} values from box");
    return list;
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    await _box.put(reminder.id, reminder);
  }

  Future<void> deleteReminder(int id) async {
    await _box.delete(id);
  }
}
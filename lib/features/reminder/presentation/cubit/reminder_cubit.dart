import 'package:flutter_bloc/flutter_bloc.dart';


import '../../domain/entities/reminder_entity.dart';
import '../../domain/usecases/add_reminder_use_case.dart';
import '../../domain/usecases/delete_reminder_use_case.dart';
import '../../domain/usecases/get_reminders_use_case.dart';
import '../../domain/usecases/update_reminder_use_case.dart';
import 'reminder_state.dart';

class ReminderCubit extends Cubit<ReminderState> {
  final AddReminderUseCase _addReminderUseCase;
  final GetRemindersUseCase _getRemindersUseCase;
  final UpdateReminderUseCase _updateReminderUseCase;
  final DeleteReminderUseCase _deleteReminderUseCase;

  ReminderCubit({
    required AddReminderUseCase addReminderUseCase,
    required GetRemindersUseCase getRemindersUseCase,
    required UpdateReminderUseCase updateReminderUseCase,
    required DeleteReminderUseCase deleteReminderUseCase,
  })  : _addReminderUseCase = addReminderUseCase,
        _getRemindersUseCase = getRemindersUseCase,
        _updateReminderUseCase = updateReminderUseCase,
        _deleteReminderUseCase = deleteReminderUseCase,
        super(const ReminderState());

  Future<void> loadReminders() async {
    print("[REMINDER_DEBUG] 10. ReminderCubit.loadReminders called");
    emit(state.copyWith(isLoading: true));

    try {
      final reminders = await _getRemindersUseCase();
      print("[REMINDER_DEBUG] 10a. loadReminders fetched ${reminders.length} reminders from usecase");

      emit(
        state.copyWith(
          isLoading: false,
          reminders: reminders,
        ),
      );
      print("[REMINDER_DEBUG] 10b. Emitted new state with ${reminders.length} reminders");
    } catch (e, stack) {
      print("[REMINDER_DEBUG] ERROR in loadReminders: $e\n$stack");
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> addReminder(ReminderEntity reminder) async {
    print("[REMINDER_DEBUG] 2. ReminderCubit.addReminder called for: ${reminder.title}");
    try {
      print("[REMINDER_DEBUG] 2a. Executing AddReminderUseCase");
      await _addReminderUseCase(reminder);
      print("[REMINDER_DEBUG] 2b. AddReminderUseCase executed successfully");

      print("[REMINDER_DEBUG] 2c. Calling loadReminders()");
      await loadReminders();
      print("[REMINDER_DEBUG] 2d. loadReminders completed after save");
    } catch (e, stack) {
      print("[REMINDER_DEBUG] ERROR in addReminder: $e\n$stack");
      emit(
        state.copyWith(
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> updateReminder(ReminderEntity reminder) async {
    try {
      await _updateReminderUseCase(reminder);

      await loadReminders();
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> deleteReminder(int id) async {
    try {
      await _deleteReminderUseCase(id);

      await loadReminders();
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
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
    emit(state.copyWith(isLoading: true));

    try {
      final reminders = await _getRemindersUseCase();

      emit(
        state.copyWith(
          isLoading: false,
          reminders: reminders,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> addReminder(ReminderEntity reminder) async {
    try {
      await _addReminderUseCase(reminder);

      await loadReminders();
    } catch (e) {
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

import '../../domain/entities/reminder_entity.dart';

class ReminderState {
  final bool isLoading;
  final List<ReminderEntity> reminders;
  final String? errorMessage;

  const ReminderState({
    this.isLoading = false,
    this.reminders = const [],
    this.errorMessage,
  });

  ReminderState copyWith({
    bool? isLoading,
    List<ReminderEntity>? reminders,
    String? errorMessage,
  }) {
    return ReminderState(
      isLoading: isLoading ?? this.isLoading,
      reminders: reminders ?? this.reminders,
      errorMessage: errorMessage,
    );
  }
}
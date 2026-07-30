import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../domain/entities/reminder_entity.dart';
import '../cubit/reminder_cubit.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController =
  TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    Future<void> _saveReminder() async {
      debugPrint("[REMINDER_DEBUG] 1. AddReminderScreen._saveReminder called");
      debugPrint("[REMINDER_DEBUG] Title: '${_titleController.text}'");
      debugPrint("[REMINDER_DEBUG] Date: $_selectedDate, Time: $_selectedTime");

      if (_titleController.text.trim().isEmpty) {
        debugPrint("[REMINDER_DEBUG] ABORTED: Title is empty");
        return;
      }

      if (_selectedDate == null || _selectedTime == null) {
        debugPrint("[REMINDER_DEBUG] ABORTED: Date or Time is null");
        return;
      }

      final reminderDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final reminder = ReminderEntity(
        id:  DateTime.now().millisecondsSinceEpoch % 2147483647,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        reminderTime: reminderDateTime,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      debugPrint("[REMINDER_DEBUG] 1a. Calling ReminderCubit.addReminder for id: ${reminder.id}");
      await context.read<ReminderCubit>().addReminder(reminder);
      debugPrint("[REMINDER_DEBUG] 1b. Finished ReminderCubit.addReminder call");

      if (!mounted) return;

      Navigator.pop(context);
    }
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text("Add Reminder"),
        backgroundColor: AppColors.bg,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Title",
              ),
            ),

            SizedBox(height: 16.h),

            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Description",
              ),
            ),

            SizedBox(height: 20.h),

            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              tileColor: Colors.white,
              leading: const Icon(Icons.calendar_month),
              title: Text(
                _selectedDate == null
                    ? "Select Date"
                    : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
              ),
              onTap: _pickDate,
            ),

            SizedBox(height: 12.h),

            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              tileColor: Colors.white,
              leading: const Icon(Icons.access_time),
              title: Text(
                _selectedTime == null
                    ? "Select Time"
                    : _selectedTime!.format(context),
              ),
              onTap: _pickTime,
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: FilledButton(
                onPressed: _saveReminder,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                ),
                child: Text(
                  "Save Reminder",
                  style: AppTextStyles.body.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
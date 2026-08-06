import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../master/presentation/cubit/master_cubit.dart';
import '../../../master/presentation/cubit/master_state.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';

class CreateTaskBottomSheet extends StatefulWidget {
  final int? goalId;

  const CreateTaskBottomSheet({
    super.key,
    this.goalId,
  });

  @override
  State<CreateTaskBottomSheet> createState() => _CreateTaskBottomSheetState();
}

class _CreateTaskBottomSheetState extends State<CreateTaskBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  int _priorityId = 2; // Medium
  bool _isImportant = false;
  DateTime? _dueDate;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );

    if (pickedDate == null || !mounted) return;

    final initialTime = TimeOfDay.fromDateTime(_dueDate ?? now);
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (!mounted) return;

    final finalDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime?.hour ?? initialTime.hour,
      pickedTime?.minute ?? initialTime.minute,
    );

    setState(() {
      _dueDate = finalDateTime;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskCubit, TaskState>(
      listenWhen: (previous, current) =>
          previous.status != current.status && current.status == TaskStatus.error,
      listener: (context, state) {
        if (state.errorMessage.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage.replaceFirst('Exception: ', '')),
            ),
          );
        }
      },
      builder: (context, state) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Create Task",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: "Task Title",
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Enter task title";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Description",
                      ),
                    ),
                    const SizedBox(height: 20),
                    BlocBuilder<MasterCubit, MasterState>(
                      builder: (context, state) {
                        return DropdownButtonFormField<int>(
                          initialValue: _priorityId,
                          decoration: const InputDecoration(
                            labelText: "Priority",
                          ),
                          items: state.priorities
                              .map(
                                (priority) => DropdownMenuItem<int>(
                                  value: priority.id,
                                  child: Text(priority.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _priorityId = value!;
                            });
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: Text(
                        _dueDate == null
                            ? "Select Due Date & Time"
                            : DateFormatter.formatDateTime(_dueDate),
                      ),
                      trailing: _dueDate != null
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _dueDate = null;
                                });
                              },
                            )
                          : const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: _pickDueDateTime,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _isImportant,
                      title: const Text("Important"),
                      onChanged: (value) {
                        setState(() {
                          _isImportant = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: state.status == TaskStatus.loading
                            ? null
                            : () async {
                                if (!_formKey.currentState!.validate()) {
                                  return;
                                }

                                await context.read<TaskCubit>().createTask(
                                      title: _titleController.text.trim(),
                                      description: _descriptionController.text.trim(),
                                      goalId: widget.goalId,
                                      priorityId: _priorityId,
                                      dueDate: _dueDate,
                                    );

                                if (!context.mounted) return;
                                if (context.read<TaskCubit>().state.status != TaskStatus.error) {
                                  Navigator.pop(context);
                                }
                              },
                        child: state.status == TaskStatus.loading
                            ? const CircularProgressIndicator()
                            : const Text("Create"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

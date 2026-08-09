import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/task_entity.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import '../widgets/subtask_checklist_widget.dart';

class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({
    super.key,
    required this.task,
    this.priorityLabel,
    this.statusLabel,
    this.goalLabel,
  });

  final TaskEntity task;
  final String? priorityLabel;
  final String? statusLabel;
  final String? goalLabel;

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late TaskEntity _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaskCubit, TaskState>(
      listener: (context, state) {
        if (state.status == TaskStatus.success) {
          final updated = state.tasks.firstWhere(
            (t) => t.id == _task.id,
            orElse: () => _task,
          );
          if (mounted) {
            setState(() {
              _task = updated;
            });
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          title: const Text('Task Details'),
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.text,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _showEditTaskDialog(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => _confirmDeleteTask(context),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () async {
                              await context.read<TaskCubit>().toggleTaskCompletion(_task.id);
                              setState(() {
                                _task = TaskEntity(
                                  id: _task.id,
                                  title: _task.title,
                                  description: _task.description,
                                  goalId: _task.goalId,
                                  isCompleted: !_task.isCompleted,
                                  priorityId: _task.priorityId,
                                  statusId: !_task.isCompleted ? 3 : 1,
                                  priorityName: _task.priorityName,
                                  statusName: !_task.isCompleted ? 'Completed' : 'Pending',
                                  goalName: _task.goalName,
                                  dueDate: _task.dueDate,
                                );
                              });
                            },
                            child: Icon(
                              _task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: _task.isCompleted ? AppColors.green : AppColors.muted,
                              size: 28.r,
                            ),
                          ),
                          SizedBox(width: 14.w),
                          Expanded(
                            child: Text(
                              _task.title,
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                                decoration:
                                    _task.isCompleted ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_task.description.isNotEmpty) ...[
                        SizedBox(height: 16.h),
                        Text(
                          "Description",
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          _task.description,
                          style: TextStyle(fontSize: 15.sp, height: 1.4),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Due Date & Time',
                        value: _task.dueDate != null
                            ? DateFormatter.formatDateTime(_task.dueDate)
                            : 'No due date set',
                        valueColor: _task.dueDate != null
                            ? AppColors.text
                            : AppColors.muted,
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        icon: Icons.flag_outlined,
                        label: 'Priority',
                        value: widget.priorityLabel ?? _task.priorityName ?? 'Medium',
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        icon: Icons.check_circle_outline,
                        label: 'Status',
                        value: _task.isCompleted ? 'Completed' : (widget.statusLabel ?? 'Pending'),
                      ),
                      if (widget.goalLabel != null || _task.goalName != null) ...[
                        const Divider(height: 24),
                        _DetailRow(
                          icon: Icons.gps_fixed_outlined,
                          label: 'Goal',
                          value: widget.goalLabel ?? _task.goalName ?? '—',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: SubtaskChecklistWidget(
                    taskId: _task.id,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showEditTaskDialog(BuildContext context) async {
    final titleController = TextEditingController(text: _task.title);
    final descriptionController = TextEditingController(text: _task.description);
    DateTime? dueDate = _task.dueDate;

    final cubit = context.read<TaskCubit>();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Task'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppTextField(controller: titleController, hintText: 'Title'),
                    SizedBox(height: 12.h),
                    AppTextField(
                      controller: descriptionController,
                      hintText: 'Description (optional)',
                    ),
                    SizedBox(height: 12.h),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: Text(
                        dueDate == null
                            ? "Set Due Date & Time"
                            : DateFormatter.formatDateTime(dueDate),
                        style: TextStyle(fontSize: 13.sp),
                      ),
                      trailing: dueDate != null
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setDialogState(() {
                                  dueDate = null;
                                });
                              },
                            )
                          : const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () async {
                        final now = DateTime.now();
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: dueDate ?? now,
                          firstDate: now.subtract(const Duration(days: 365)),
                          lastDate: now.add(const Duration(days: 365 * 5)),
                        );
                        if (pickedDate == null) return;
                        if (!context.mounted) return;

                        final initialTime = TimeOfDay.fromDateTime(dueDate ?? now);
                        final pickedTime = await showTimePicker(
                          context: context,
                          initialTime: initialTime,
                        );

                        setDialogState(() {
                          dueDate = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            pickedTime?.hour ?? initialTime.hour,
                            pickedTime?.minute ?? initialTime.minute,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );

    if (submitted != true || !mounted) return;

    final title = titleController.text.trim();
    if (title.isEmpty) return;

    await cubit.updateTask(
          _task.id,
          title: title,
          description: descriptionController.text.trim().isEmpty
              ? null
              : descriptionController.text.trim(),
          dueDate: dueDate,
        );
  }

  Future<void> _confirmDeleteTask(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: const Text('Are you sure you want to delete this task?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    await context.read<TaskCubit>().deleteTask(_task.id);
    if (!mounted) return;
    Navigator.pop(context);
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20.r, color: AppColors.green),
        SizedBox(width: 12.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.muted,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.text,
            ),
          ),
        ),
      ],
    );
  }
}

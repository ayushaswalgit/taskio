import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/task_entity.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import 'task_details_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TaskCubit>().loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskCubit, TaskState>(
      listener: (context, state) {
        if (state.status == TaskStatus.error && state.errorMessage.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_formatError(state.errorMessage))),
          );
        }
      },
      builder: (context, state) {
        if (state.isLoading && state.tasks.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => context.read<TaskCubit>().loadTasks(),
              child: state.tasks.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(height: 120.h),
                        const Center(child: Text('No tasks yet')),
                      ],
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 88.h),
                      itemCount: state.tasks.length,
                      separatorBuilder: (_, __) => SizedBox(height: 10.h),
                      itemBuilder: (context, index) {
                        final task = state.tasks[index];
                        return _TaskTile(
                          task: task,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TaskDetailsScreen(task: task),
                              ),
                            );
                          },
                          onToggle: () => context.read<TaskCubit>().toggleTaskCompletion(task.id),
                          onEdit: () => _showTaskFormDialog(context, task: task),
                          onDelete: () => context.read<TaskCubit>().deleteTask(task.id),
                        );
                      },
                    ),
            ),
            if (state.isLoading && state.tasks.isNotEmpty)
              const Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(),
              ),
            Positioned(
              right: 16.w,
              bottom: 16.h,
              child: FloatingActionButton(
                onPressed: () => _showTaskFormDialog(context),
                child: const Icon(Icons.add),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showTaskFormDialog(BuildContext context, {TaskEntity? task}) async {
    final titleController = TextEditingController(text: task?.title ?? '');
    final descriptionController = TextEditingController(text: task?.description ?? '');
    DateTime? dueDate = task?.dueDate;
    final isEdit = task != null;

    final cubit = context.read<TaskCubit>();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Task' : 'Create Task'),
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
                  child: Text(isEdit ? 'Update' : 'Create'),
                ),
              ],
            );
          },
        );
      },
    );

    if (submitted != true || !context.mounted) return;

    final title = titleController.text.trim();
    if (title.isEmpty) return;

    final description = descriptionController.text.trim();
    final descriptionValue = description.isEmpty ? null : description;

    if (isEdit) {
      await cubit.updateTask(
        task.id,
        title: title,
        description: descriptionValue,
        dueDate: dueDate,
      );
    } else {
      await cubit.createTask(
        title: title,
        description: descriptionValue,
        priorityId: 2,
        dueDate: dueDate,
      );
    }
  }

  String _formatError(String message) {
    return message.replaceFirst('Exception: ', '');
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.onTap,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final TaskEntity task;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontSize: 15.sp,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description.isNotEmpty) Text(task.description),
            if (task.dueDate != null) ...[
              SizedBox(height: 4.h),
              Row(
                children: [
                  Icon(Icons.access_time, size: 14.r, color: Colors.grey),
                  SizedBox(width: 4.w),
                  Text(
                    DateFormatter.formatShort(task.dueDate),
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey[700]),
                  ),
                ],
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit_outlined), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}

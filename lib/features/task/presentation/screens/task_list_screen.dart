import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/due_date_category.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/utils/recurrence_helper.dart';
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

        final tasks = state.tasks;
        final overdueTasks = tasks.where((t) => t.dueDateCategory == DueDateCategory.overdue).toList();
        final todayTasks = tasks.where((t) => t.dueDateCategory == DueDateCategory.today).toList();
        final upcomingTasks = tasks.where((t) => t.dueDateCategory == DueDateCategory.upcoming).toList();
        final noDueDateTasks = tasks.where((t) => t.dueDateCategory == DueDateCategory.noDueDate).toList();
        final completedTasks = tasks.where((t) => t.dueDateCategory == DueDateCategory.completed).toList();

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => context.read<TaskCubit>().loadTasks(),
              child: tasks.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(height: 120.h),
                        const Center(child: Text('No tasks yet')),
                      ],
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 88.h),
                      children: [
                        if (overdueTasks.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Overdue',
                            count: overdueTasks.length,
                            color: const Color(0xFFE53935),
                            icon: Icons.warning_amber_rounded,
                          ),
                          SizedBox(height: 8.h),
                          ...overdueTasks.map((t) => _buildTile(t)),
                          SizedBox(height: 16.h),
                        ],
                        if (todayTasks.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Today',
                            count: todayTasks.length,
                            color: AppColors.green,
                            icon: Icons.today_rounded,
                          ),
                          SizedBox(height: 8.h),
                          ...todayTasks.map((t) => _buildTile(t)),
                          SizedBox(height: 16.h),
                        ],
                        if (upcomingTasks.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Upcoming',
                            count: upcomingTasks.length,
                            color: const Color(0xFF5B6BE8),
                            icon: Icons.upcoming_rounded,
                          ),
                          SizedBox(height: 8.h),
                          ...upcomingTasks.map((t) => _buildTile(t)),
                          SizedBox(height: 16.h),
                        ],
                        if (noDueDateTasks.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'No Due Date',
                            count: noDueDateTasks.length,
                            color: const Color(0xFF7A8099),
                            icon: Icons.notes_rounded,
                          ),
                          SizedBox(height: 8.h),
                          ...noDueDateTasks.map((t) => _buildTile(t)),
                          SizedBox(height: 16.h),
                        ],
                        if (completedTasks.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Completed',
                            count: completedTasks.length,
                            color: const Color(0xFF43A047),
                            icon: Icons.task_alt_rounded,
                          ),
                          SizedBox(height: 8.h),
                          ...completedTasks.map((t) => _buildTile(t)),
                        ],
                      ],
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

  Widget _buildTile(TaskEntity task) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: _TaskTile(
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
      ),
    );
  }

  Future<void> _showTaskFormDialog(BuildContext context, {TaskEntity? task}) async {
    final titleController = TextEditingController(text: task?.title ?? '');
    final descriptionController = TextEditingController(text: task?.description ?? '');
    DateTime? dueDate = task?.dueDate;
    String recurrenceType = task?.recurrenceType ?? 'none';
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
                    SizedBox(height: 12.h),
                    DropdownButtonFormField<String>(
                      initialValue: recurrenceType,
                      decoration: InputDecoration(
                        labelText: 'Recurrence',
                        prefixIcon: const Icon(Icons.repeat_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'none', child: Text('No Recurrence')),
                        DropdownMenuItem(value: 'daily', child: Text('🔁 Daily')),
                        DropdownMenuItem(value: 'weekly', child: Text('🔁 Weekly')),
                        DropdownMenuItem(value: 'monthly', child: Text('🔁 Monthly')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            recurrenceType = val;
                          });
                        }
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
        recurrenceType: recurrenceType,
      );
    } else {
      await cubit.createTask(
        title: title,
        description: descriptionValue,
        priorityId: 2,
        dueDate: dueDate,
        recurrenceType: recurrenceType,
      );
    }
  }

  String _formatError(String message) {
    return message.replaceFirst('Exception: ', '');
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18.sp, color: color),
        SizedBox(width: 6.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 15.sp,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        SizedBox(width: 8.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 11.sp,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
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
    final isOverdue = task.isOverdue;
    final isToday = task.isToday;
    final isDone = task.isCompleted;
    final recurrenceLabel = RecurrenceHelper.formatLabel(task.recurrenceType);

    Color borderColor = Colors.transparent;
    if (isOverdue) {
      borderColor = const Color(0xFFE53935).withValues(alpha: 0.4);
    } else if (isToday && !isDone) {
      borderColor = AppColors.green.withValues(alpha: 0.4);
    }

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: borderColor, width: isOverdue || (isToday && !isDone) ? 1.5 : 0),
      ),
      color: isOverdue ? const Color(0xFFFFEBEE).withValues(alpha: 0.3) : Colors.white,
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          value: task.isCompleted,
          activeColor: AppColors.green,
          onChanged: (_) => onToggle(),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                task.title,
                style: TextStyle(
                  fontSize: 15.sp,
                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                  color: isDone ? const Color(0xFF9FA5C0) : const Color(0xFF1A1D2E),
                ),
              ),
            ),
            if (isOverdue)
              Container(
                margin: EdgeInsets.only(left: 6.w),
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  'Overdue',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFD32F2F),
                  ),
                ),
              )
            else if (isToday && !isDone)
              Container(
                margin: EdgeInsets.only(left: 6.w),
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  'Today',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.green,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description.isNotEmpty) Text(task.description),
            Row(
              children: [
                if (task.dueDate != null) ...[
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14.r,
                        color: isOverdue
                            ? const Color(0xFFD32F2F)
                            : (isToday ? AppColors.green : Colors.grey),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        DateFormatter.formatShort(task.dueDate),
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: isOverdue ? FontWeight.w600 : FontWeight.w400,
                          color: isOverdue
                              ? const Color(0xFFD32F2F)
                              : (isToday ? AppColors.green : Colors.grey[700]),
                        ),
                      ),
                    ],
                  ),
                ],
                if (recurrenceLabel != null) ...[
                  if (task.dueDate != null) SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5B6BE8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      recurrenceLabel,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF5B6BE8),
                      ),
                    ),
                  ),
                ],
              ],
            ),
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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../home/presentation/cubit/home_cubit.dart';
import '../../../task/domain/entities/task_entity.dart';
import '../../../task/presentation/cubit/task_cubit.dart';
import '../../../task/presentation/cubit/task_state.dart';
import '../../../task/presentation/screens/task_details_screen.dart';
import '../../../task/presentation/widgets/create_task_bottom_sheet.dart';
import '../../domain/entities/goal_entity.dart';
import '../cubit/goal_cubit.dart';
import '../cubit/goal_state.dart';

class GoalDetailsScreen extends StatefulWidget {
  const GoalDetailsScreen({
    super.key,
    required this.goal,
  });

  final GoalEntity goal;

  @override
  State<GoalDetailsScreen> createState() => _GoalDetailsScreenState();
}

class _GoalDetailsScreenState extends State<GoalDetailsScreen> {
  late GoalEntity _goal;

  @override
  void initState() {
    super.initState();
    _goal = widget.goal;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskCubit>().loadGoalTasks(_goal.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final goalColor = GoalColorHelper.fromString(_goal.color);

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          context.read<TaskCubit>().loadTasks();
          context.read<HomeCubit>().loadDashboard();
        }
      },
      child: Scaffold(
      backgroundColor: const Color(0xffF5F5F5),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
        backgroundColor: goalColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(_goal.title),
        actions: [
          IconButton(
            onPressed: () => _showGoalFormDialog(context),
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: () => _confirmDeleteGoal(context),
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: goalColor,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => CreateTaskBottomSheet(goalId: _goal.id),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      body: BlocConsumer<TaskCubit, TaskState>(
        listener: (context, state) {
          if (state.status == TaskStatus.error && state.errorMessage.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_formatError(state.errorMessage))),
            );
          }
        },
        builder: (context, state) {
          final tasks = state.tasks;
          final completedCount = tasks.where((task) => task.isCompleted).length;
          final progress = tasks.isEmpty ? 0.0 : completedCount / tasks.length;

          return RefreshIndicator(
            onRefresh: () => context.read<TaskCubit>().loadGoalTasks(_goal.id),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: goalColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _goal.title,
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _goal.description.isEmpty ? 'No description' : _goal.description,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Progress',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.white24,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$completedCount / ${tasks.length} Tasks Completed',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Tasks',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                if (state.isLoading && tasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (tasks.isEmpty)
                   Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.w),
                    child: Center(child: Text('No tasks yet')),
                  )
                else
                  ...tasks.map(
                    (task) => _GoalTaskTile(
                      task: task,
                      onToggle: () => context.read<TaskCubit>().toggleTaskCompletion(task.id),
                      onEdit: () => _showTaskFormDialog(context, task: task),
                      onDelete: () => _confirmDeleteTask(context, task),
                    ),
                  ),
                 SizedBox(height: 100.h),
              ],
            ),
          );
        },
      ),
    ),
    );
  }
  Future<void> _confirmDeleteTask(
      BuildContext context,
      TaskEntity task,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: const Text(
            'Are you sure you want to delete this task?',
          ),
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

    context.read<TaskCubit>().deleteTask(
      task.id,
      refreshGoalId: _goal.id,
    );
  }
  Future<void> _showGoalFormDialog(BuildContext context) async {
    final titleController = TextEditingController(text: _goal.title);
    final descriptionController = TextEditingController(text: _goal.description);

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(controller: titleController, hintText: 'Title'),
              SizedBox(height: 12.h),
              AppTextField(
                controller: descriptionController,
                hintText: 'Description (optional)',
              ),
            ],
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

    if (submitted != true || !mounted) return;

    final title = titleController.text.trim();
    if (title.isEmpty) return;

    final description = descriptionController.text.trim();
    try {
      final updated = await context.read<GoalCubit>().updateGoal(
            _goal.id,
            title: title,
            description: description.isEmpty ? null : description,
          );
      if (!mounted) return;
      setState(() => _goal = updated);
    } catch (_) {
      if (!mounted) return;
      final goalState = context.read<GoalCubit>().state;
      if (goalState.status == GoalStatus.error && goalState.errorMessage.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_formatError(goalState.errorMessage))),
        );
      }
    }
  }

  Future<void> _confirmDeleteGoal(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Goal'),
          content: const Text('Are you sure you want to delete this goal?'),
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

    try {
      await context.read<GoalCubit>().deleteGoal(_goal.id);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      final goalState = context.read<GoalCubit>().state;
      if (goalState.status == GoalStatus.error && goalState.errorMessage.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_formatError(goalState.errorMessage))),
        );
      }
    }
  }

  Future<void> _showTaskFormDialog(BuildContext context, {required TaskEntity task}) async {
    final titleController = TextEditingController(text: task.title);
    final descriptionController = TextEditingController(text: task.description);
    DateTime? dueDate = task.dueDate;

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

    final description = descriptionController.text.trim();
    await cubit.updateTask(
          task.id,
          title: title,
          description: description.isEmpty ? null : description,
          goalId: _goal.id,
          dueDate: dueDate,
          refreshGoalId: _goal.id,
        );
  }

  String _formatError(String message) {
    return message.replaceFirst('Exception: ', '');
  }
}

class _GoalTaskTile extends StatelessWidget {
  const _GoalTaskTile({
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final TaskEntity task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaskDetailsScreen(task: task),
            ),
          );
        },
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          task.title,
          style: TextStyle(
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

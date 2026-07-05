import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/task_entity.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';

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
/*    final goalIdController = TextEditingController(text: task?.goalId);*/
    final isEdit = task != null;

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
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
              /*  AppTextField(
                  controller: goalIdController,
                  hintText: 'Goal ID (optional)',
                )*/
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

    if (submitted != true || !context.mounted) return;

    final title = titleController.text.trim();
    if (title.isEmpty) return;

    final cubit = context.read<TaskCubit>();
    final description = descriptionController.text.trim();
    final descriptionValue = description.isEmpty ? null : description;
/*    final goalId = goalIdController.text.trim();*/

    if (isEdit) {
      await cubit.updateTask(
        task.id,
        title: title,
        description: descriptionValue,
      );
    } else {
      await cubit.createTask(
        title: title,
        description: descriptionValue,
        priorityId: 2,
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
      child: ListTile(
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
           // if (task.goalId.isNotEmpty) Text('Goal: ${task.goalId}'),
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

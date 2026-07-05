import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/goal_entity.dart';
import '../cubit/goal_cubit.dart';
import '../cubit/goal_state.dart';
import 'goal_details_screen.dart';

class GoalListScreen extends StatefulWidget {
  const GoalListScreen({super.key});

  @override
  State<GoalListScreen> createState() => _GoalListScreenState();
}

class _GoalListScreenState extends State<GoalListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<GoalCubit>().loadGoals();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GoalCubit, GoalState>(
      listener: (context, state) {
        if (state.status == GoalStatus.error && state.errorMessage.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_formatError(state.errorMessage))),
          );
        }
      },
      builder: (context, state) {
        if (state.isLoading && state.goals.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => context.read<GoalCubit>().loadGoals(),
              child: state.goals.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(height: 120.h),
                        const Center(child: Text('No goals yet')),
                      ],
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 88.h),
                      itemCount: state.goals.length,
                      separatorBuilder: (_, __) => SizedBox(height: 10.h),
                      itemBuilder: (context, index) {
                        final goal = state.goals[index];
                        return _GoalTile(
                          goal: goal,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => GoalDetailsScreen(goal: goal),
                              ),
                            );
                          },
                          onToggle: () => context.read<GoalCubit>().toggleGoalCompletion(goal.id),
                          onEdit: () => _showGoalFormDialog(context, goal: goal),
                          onDelete: () => context.read<GoalCubit>().deleteGoal(goal.id),
                        );
                      },
                    ),
            ),
            if (state.isLoading && state.goals.isNotEmpty)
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
                onPressed: () => _showGoalFormDialog(context),
                child: const Icon(Icons.add),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showGoalFormDialog(BuildContext context, {GoalEntity? goal}) async {
    final titleController = TextEditingController(text: goal?.title ?? '');
    final descriptionController = TextEditingController(text: goal?.description ?? '');
    final isEdit = goal != null;

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isEdit ? 'Edit Goal' : 'Create Goal'),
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
              child: Text(isEdit ? 'Update' : 'Create'),
            ),
          ],
        );
      },
    );

    if (submitted != true || !context.mounted) return;

    final title = titleController.text.trim();
    if (title.isEmpty) return;

    final cubit = context.read<GoalCubit>();
    final description = descriptionController.text.trim();
    final descriptionValue = description.isEmpty ? null : description;

    if (isEdit) {
      await cubit.updateGoal(
        goal.id,
        title: title,
        description: descriptionValue,
      );
    } else {
      await cubit.createGoal(
        color: 'blue',
        title: title,
        description: descriptionValue,
      );
    }
  }

  String _formatError(String message) {
    return message.replaceFirst('Exception: ', '');
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.goal,
    required this.onTap,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final GoalEntity goal;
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
          value: goal.isCompleted,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          goal.title,
          style: TextStyle(
            fontSize: 15.sp,
            decoration: goal.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: goal.description.isEmpty ? null : Text(goal.description),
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

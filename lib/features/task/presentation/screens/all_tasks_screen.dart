import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../goal/domain/entities/goal_entity.dart';
import '../../../goal/presentation/cubit/goal_cubit.dart';
import '../../../goal/presentation/cubit/goal_state.dart';
import '../../../master/domain/entities/priority_entity.dart';
import '../../../master/domain/entities/task_status_entity.dart';
import '../../../master/presentation/cubit/master_cubit.dart';
import '../../../master/presentation/cubit/master_state.dart';
import '../../domain/entities/task_entity.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import 'task_details_screen.dart';

class AllTasksScreen extends StatefulWidget {
  const AllTasksScreen({super.key});

  @override
  State<AllTasksScreen> createState() => _AllTasksScreenState();
}

class _AllTasksScreenState extends State<AllTasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskCubit>().loadTasks();
      final goals = context.read<GoalCubit>().state.goals;
      if (goals.isEmpty) {
        context.read<GoalCubit>().loadGoals();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('All Tasks'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: BlocConsumer<TaskCubit, TaskState>(
        listener: (context, state) {
          if (state.status == TaskStatus.error && state.errorMessage.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_formatError(state.errorMessage))),
            );
          }
        },
        builder: (context, taskState) {
          if (taskState.isLoading && taskState.tasks.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: AppColors.green));
          }

          return Stack(
            children: [
              RefreshIndicator(
                color: AppColors.green,
                onRefresh: () => context.read<TaskCubit>().loadTasks(),
                child: taskState.tasks.isEmpty
                    ? ListView(
                        children: [
                          SizedBox(height: 120.h),
                          const Center(child: Text('No tasks yet')),
                        ],
                      )
                    : BlocBuilder<GoalCubit, GoalState>(
                        builder: (context, goalState) {
                          return BlocBuilder<MasterCubit, MasterState>(
                            builder: (context, masterState) {
                              final goalNames = _goalNameLookup(goalState.goals);

                              return ListView.separated(
                                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                                itemCount: taskState.tasks.length,
                                separatorBuilder: (_, __) => SizedBox(height: 10.h),
                                itemBuilder: (context, index) {
                                  final task = taskState.tasks[index];
                                  final priorityLabel = _priorityLabel(
                                    task,
                                    masterState.priorities,
                                  );
                                  final statusLabel = _statusLabel(
                                    task,
                                    masterState.taskStatuses,
                                  );
                                  final goalLabel = _goalLabel(task, goalNames);

                                  return _AllTaskCard(
                                    task: task,
                                    priorityLabel: priorityLabel,
                                    statusLabel: statusLabel,
                                    goalLabel: goalLabel,
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => TaskDetailsScreen(
                                            task: task,
                                            priorityLabel: priorityLabel,
                                            statusLabel: statusLabel,
                                            goalLabel: goalLabel,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
              ),
              if (taskState.isLoading && taskState.tasks.isNotEmpty)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(color: AppColors.green),
                ),
            ],
          );
        },
      ),
    );
  }

  Map<int, String> _goalNameLookup(List<GoalEntity> goals) {
    return {for (final goal in goals) goal.id: goal.title};
  }

  String _priorityLabel(TaskEntity task, List<PriorityEntity> priorities) {
    if (task.priorityName != null && task.priorityName!.isNotEmpty) {
      return task.priorityName!;
    }
    if (task.priorityId != null) {
      for (final priority in priorities) {
        if (priority.id == task.priorityId) return priority.name;
      }
    }
    return '—';
  }

  String _statusLabel(TaskEntity task, List<TaskStatusEntity> statuses) {
    if (task.isCompleted) return 'Completed';
    if (task.statusName != null && task.statusName!.isNotEmpty) {
      return task.statusName!;
    }
    if (task.statusId != null) {
      for (final status in statuses) {
        if (status.id == task.statusId) return status.name;
      }
    }
    return 'Pending';
  }

  String? _goalLabel(TaskEntity task, Map<int, String> goalNames) {
    if (task.goalName != null && task.goalName!.isNotEmpty) {
      return task.goalName;
    }
    if (task.goalId != null) {
      return goalNames[task.goalId];
    }
    return null;
  }

  String _formatError(String message) {
    return message.replaceFirst('Exception: ', '');
  }
}

class _AllTaskCard extends StatelessWidget {
  const _AllTaskCard({
    required this.task,
    required this.priorityLabel,
    required this.statusLabel,
    required this.goalLabel,
    required this.onTap,
  });

  final TaskEntity task;
  final String priorityLabel;
  final String statusLabel;
  final String? goalLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                task.isCompleted ? Icons.check_circle : Icons.circle_outlined,
                color: task.isCompleted ? AppColors.green : AppColors.muted,
                size: 22.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        task.description,
                        style: TextStyle(fontSize: 13.sp, color: AppColors.muted),
                      ),
                    ],
                    SizedBox(height: 8.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 6.h,
                      children: [
                        if (task.dueDate != null)
                          _InfoChip(
                            label: 'Due',
                            value: DateFormatter.formatShort(task.dueDate),
                          ),
                        _InfoChip(label: 'Priority', value: priorityLabel),
                        _InfoChip(label: 'Status', value: statusLabel),
                        if (goalLabel != null)
                          _InfoChip(label: 'Goal', value: goalLabel!),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.muted, size: 22.r),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.greenSoft,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(fontSize: 11.sp, color: AppColors.green, fontWeight: FontWeight.w600),
      ),
    );
  }
}

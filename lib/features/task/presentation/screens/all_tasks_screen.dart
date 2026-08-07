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
import '../../domain/entities/due_date_category.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/utils/recurrence_helper.dart';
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

          final tasks = taskState.tasks;
          final overdueTasks = tasks.where((t) => t.dueDateCategory == DueDateCategory.overdue).toList();
          final todayTasks = tasks.where((t) => t.dueDateCategory == DueDateCategory.today).toList();
          final upcomingTasks = tasks.where((t) => t.dueDateCategory == DueDateCategory.upcoming).toList();
          final noDueDateTasks = tasks.where((t) => t.dueDateCategory == DueDateCategory.noDueDate).toList();
          final completedTasks = tasks.where((t) => t.dueDateCategory == DueDateCategory.completed).toList();

          return Stack(
            children: [
              RefreshIndicator(
                color: AppColors.green,
                onRefresh: () => context.read<TaskCubit>().loadTasks(),
                child: tasks.isEmpty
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

                              return ListView(
                                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                                children: [
                                  if (overdueTasks.isNotEmpty) ...[
                                    _SectionHeader(
                                      title: 'Overdue',
                                      count: overdueTasks.length,
                                      color: const Color(0xFFE53935),
                                      icon: Icons.warning_amber_rounded,
                                    ),
                                    SizedBox(height: 8.h),
                                    ...overdueTasks.map(
                                      (t) => _buildCard(t, masterState, goalNames),
                                    ),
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
                                    ...todayTasks.map(
                                      (t) => _buildCard(t, masterState, goalNames),
                                    ),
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
                                    ...upcomingTasks.map(
                                      (t) => _buildCard(t, masterState, goalNames),
                                    ),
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
                                    ...noDueDateTasks.map(
                                      (t) => _buildCard(t, masterState, goalNames),
                                    ),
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
                                    ...completedTasks.map(
                                      (t) => _buildCard(t, masterState, goalNames),
                                    ),
                                  ],
                                ],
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

  Widget _buildCard(
    TaskEntity task,
    MasterState masterState,
    Map<int, String> goalNames,
  ) {
    final priorityLabel = _priorityLabel(task, masterState.priorities);
    final statusLabel = _statusLabel(task, masterState.taskStatuses);
    final goalLabel = _goalLabel(task, goalNames);

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: _AllTaskCard(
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
                color: task.isCompleted
                    ? AppColors.green
                    : (isOverdue ? const Color(0xFFE53935) : AppColors.muted),
                size: 22.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                              color: isDone ? const Color(0xFF9FA5C0) : const Color(0xFF1A1D2E),
                            ),
                          ),
                        ),
                        if (isOverdue)
                          Container(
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
                            color: isOverdue
                                ? const Color(0xFFD32F2F)
                                : (isToday ? AppColors.green : AppColors.green),
                            backgroundColor: isOverdue
                                ? const Color(0xFFFFEBEE)
                                : AppColors.greenSoft,
                          ),
                        if (recurrenceLabel != null)
                          _InfoChip(
                            label: 'Repeat',
                            value: recurrenceLabel,
                            color: const Color(0xFF5B6BE8),
                            backgroundColor: const Color(0xFFEEF0FD),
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
  const _InfoChip({
    required this.label,
    required this.value,
    this.color,
    this.backgroundColor,
  });

  final String label;
  final String value;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.green;
    final chipBg = backgroundColor ?? AppColors.greenSoft;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: chipBg,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(fontSize: 11.sp, color: chipColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}

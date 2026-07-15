import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GoalCubit>().loadGoals();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('All Goals'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: BlocConsumer<GoalCubit, GoalState>(
        listener: (context, state) {
          if (state.status == GoalStatus.error &&
              state.errorMessage.isNotEmpty &&
              state.goals.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_formatError(state.errorMessage))),
            );
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.goals.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.green),
            );
          }

          if (state.status == GoalStatus.error && state.goals.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48.r, color: AppColors.muted),
                    SizedBox(height: 12.h),
                    Text(
                      _formatError(state.errorMessage),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14.sp, color: AppColors.muted),
                    ),
                    SizedBox(height: 16.h),
                    FilledButton(
                      onPressed: () => context.read<GoalCubit>().loadGoals(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Stack(
            children: [
              RefreshIndicator(
                color: AppColors.green,
                onRefresh: () => context.read<GoalCubit>().loadGoals(),
                child: state.goals.isEmpty
                    ? ListView(
                        children: [
                          SizedBox(height: 120.h),
                          const Center(child: Text('No goals yet')),
                        ],
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                        itemCount: state.goals.length,
                        separatorBuilder: (_, __) => SizedBox(height: 10.h),
                        itemBuilder: (context, index) {
                          final goal = state.goals[index];
                          return _GoalCard(
                            goal: goal,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => GoalDetailsScreen(goal: goal),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
              if (state.isLoading && state.goals.isNotEmpty)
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

  String _formatError(String message) {
    return message.replaceFirst('Exception: ', '');
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.onTap,
  });

  final GoalEntity goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final goalColor = GoalColorHelper.fromString(goal.color);
    final colorLabel = _colorLabel(goal.color);
    final statusLabel = goal.isCompleted ? 'Completed' : 'In Progress';
    final progressValue = goal.isCompleted ? 1.0 : 0.0;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4.w,
                height: 52.h,
                decoration: BoxDecoration(
                  color: goalColor,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(width: 12.w),
              Icon(
                goal.isCompleted ? Icons.check_circle : Icons.circle_outlined,
                color: goal.isCompleted ? AppColors.green : AppColors.muted,
                size: 22.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        decoration:
                            goal.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (goal.description.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        goal.description,
                        style: TextStyle(fontSize: 13.sp, color: AppColors.muted),
                      ),
                    ],
                    SizedBox(height: 8.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: LinearProgressIndicator(
                        value: progressValue,
                        minHeight: 6.h,
                        backgroundColor: AppColors.greenSoft,
                        color: AppColors.green,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 6.h,
                      children: [
                        _InfoChip(label: 'Color', value: colorLabel),
                        _InfoChip(label: 'Status', value: statusLabel),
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

  String _colorLabel(String? color) {
    final value = (color ?? 'blue').trim();
    if (value.isEmpty) return 'Blue';
    return value[0].toUpperCase() + value.substring(1).toLowerCase();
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
        style: TextStyle(
          fontSize: 11.sp,
          color: AppColors.green,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

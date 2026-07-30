import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../goal/domain/entities/goal_entity.dart';
import '../../../task/domain/entities/task_entity.dart';

enum SearchResultType { goal, task }

class SearchResultTile extends StatelessWidget {
  final GoalEntity? goal;
  final TaskEntity? task;
  final VoidCallback onTap;

  const SearchResultTile.goal({
    super.key,
    required GoalEntity this.goal,
    required this.onTap,
  }) : task = null;

  const SearchResultTile.task({
    super.key,
    required TaskEntity this.task,
    required this.onTap,
  }) : goal = null;

  bool get isGoal => goal != null;

  @override
  Widget build(BuildContext context) {
    final title = isGoal ? goal!.title : task!.title;
    final description = isGoal ? goal!.description : task!.description;
    final isCompleted = isGoal ? goal!.isCompleted : task!.isCompleted;

    Color iconColor = AppColors.green;
    if (isGoal && goal!.color != null) {
      iconColor = GoalColorHelper.fromString(goal!.color);
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Padding(
            padding: EdgeInsets.all(14.r),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    isGoal
                        ? Icons.track_changes_rounded
                        : (isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.task_alt_rounded),
                    color: iconColor,
                    size: 20.r,
                  ),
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
                              title,
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w700,
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          _TypeBadge(
                            label: isGoal ? 'Goal' : 'Task',
                            color: isGoal ? AppColors.green : Colors.blue,
                          ),
                        ],
                      ),
                      if (description.isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        Text(
                          description,
                          style: AppTextStyles.muted.copyWith(
                            fontSize: 12.sp,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (!isGoal && task != null) ...[
                        SizedBox(height: 8.h),
                        Wrap(
                          spacing: 6.w,
                          runSpacing: 4.h,
                          children: [
                            if (task!.goalName != null && task!.goalName!.isNotEmpty)
                              _TagChip(
                                label: task!.goalName!,
                                icon: Icons.flag_outlined,
                                color: AppColors.green,
                              ),
                            if (task!.priorityName != null && task!.priorityName!.isNotEmpty)
                              _TagChip(
                                label: task!.priorityName!,
                                icon: Icons.error_outline_rounded,
                                color: Colors.orange,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _TypeBadge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.muted.copyWith(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _TagChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10.r, color: color),
          SizedBox(width: 4.w),
          Text(
            label,
            style: AppTextStyles.muted.copyWith(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

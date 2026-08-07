import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../task/domain/entities/due_date_category.dart';
import '../../../task/domain/entities/task_entity.dart';
import '../../../task/domain/utils/recurrence_helper.dart';

/// Clean, responsive task card with smart due date indicators and recurrence badges.
class TodayTaskTile extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;

  const TodayTaskTile({
    super.key,
    required this.task,
    this.onTap,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = task.isCompleted;
    final isOverdue = task.isOverdue;
    final isToday = task.isToday;
    final recurrenceLabel = RecurrenceHelper.formatLabel(task.recurrenceType);

    Color borderColor = const Color(0xFFEEF0F6);
    if (isOverdue) {
      borderColor = const Color(0xFFE53935).withValues(alpha: 0.4);
    } else if (isToday && !isDone) {
      borderColor = AppColors.green.withValues(alpha: 0.4);
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: isOverdue ? const Color(0xFFFFEBEE).withValues(alpha: 0.3) : Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: borderColor,
          width: isOverdue || (isToday && !isDone) ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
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
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                // Status circle / check button
                GestureDetector(
                  onTap: onToggle,
                  behavior: HitTestBehavior.opaque,
                  child: _StatusCircle(isCompleted: isDone, isOverdue: isOverdue),
                ),
                SizedBox(width: 12.w),
                // Task details (title + optional goalName / description / due date)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                                color: isDone
                                    ? const Color(0xFF9FA5C0)
                                    : const Color(0xFF1A1D2E),
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                decorationColor: const Color(0xFF9FA5C0),
                              ),
                            ),
                          ),
                          if (isOverdue) ...[
                            SizedBox(width: 6.w),
                            _DueDateBadge(
                              label: 'Overdue',
                              backgroundColor: const Color(0xFFE53935).withValues(alpha: 0.12),
                              textColor: const Color(0xFFD32F2F),
                              icon: Icons.warning_amber_rounded,
                            ),
                          ] else if (isToday && !isDone) ...[
                            SizedBox(width: 6.w),
                            _DueDateBadge(
                              label: 'Today',
                              backgroundColor: AppColors.green.withValues(alpha: 0.12),
                              textColor: AppColors.green,
                              icon: Icons.access_time_filled_rounded,
                            ),
                          ],
                        ],
                      ),
                      if (task.goalName != null && task.goalName!.isNotEmpty) ...[
                        SizedBox(height: 3.h),
                        Text(
                          task.goalName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF9FA5C0),
                          ),
                        ),
                      ] else if (task.description.isNotEmpty) ...[
                        SizedBox(height: 3.h),
                        Text(
                          task.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF9FA5C0),
                          ),
                        ),
                      ],
                      Row(
                        children: [
                          if (task.dueDate != null) ...[
                            SizedBox(height: 4.h),
                            Text(
                              'Due: ${DateFormatter.formatShort(task.dueDate)}',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontFamily: 'Poppins',
                                fontWeight: isOverdue ? FontWeight.w600 : FontWeight.w400,
                                color: isOverdue
                                    ? const Color(0xFFD32F2F)
                                    : (isToday ? AppColors.green : const Color(0xFF9FA5C0)),
                              ),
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
                                  fontSize: 9.sp,
                                  fontFamily: 'Poppins',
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
                ),
                SizedBox(width: 8.w),
                // Priority badge
                if (task.priorityName != null && task.priorityName!.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: _priorityColor(task.priorityName).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      task.priorityName!,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: _priorityColor(task.priorityName),
                      ),
                    ),
                  ),
                SizedBox(width: 4.w),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18.sp,
                  color: const Color(0xFFC4C7D7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _priorityColor(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'high':
        return const Color(0xFFE53935);
      case 'medium':
        return const Color(0xFFFFA000);
      case 'low':
        return const Color(0xFF43A047);
      default:
        return AppColors.green;
    }
  }
}

class _DueDateBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;

  const _DueDateBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10.sp, color: textColor),
          SizedBox(width: 3.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.sp,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCircle extends StatelessWidget {
  final bool isCompleted;
  final bool isOverdue;
  const _StatusCircle({required this.isCompleted, required this.isOverdue});

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return Container(
        width: 24.w,
        height: 24.w,
        decoration: BoxDecoration(
          color: AppColors.green,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded, color: Colors.white, size: 15.sp),
      );
    }
    return Container(
      width: 24.w,
      height: 24.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isOverdue ? const Color(0xFFE53935) : const Color(0xFFC4C7D7),
          width: 1.8,
        ),
      ),
    );
  }
}

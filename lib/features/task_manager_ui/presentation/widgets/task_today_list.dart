import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../tasks_home/domain/entities/task_today_entity.dart';

class TaskTodayList extends StatelessWidget {
  const TaskTodayList({
    required this.tasks,
    super.key,
  });

  final List<TaskTodayEntity> tasks;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Center(
          child: Text(
            'No tasks for this category',
            style: AppTextStyles.muted,
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final t in tasks) ...[
          AppCard(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22.r,
                  height: 22.r,
                  margin: EdgeInsets.only(top: 2.h),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.isCompleted ? AppColors.greenSoft : Colors.transparent,
                    border: Border.all(
                      color: t.isCompleted ? AppColors.greenSoft : AppColors.line,
                      width: 1.2,
                    ),
                  ),
                  child: t.isCompleted
                      ? Icon(Icons.check_rounded, size: 16.r, color: AppColors.green)
                      : null,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          decoration:
                              t.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14.r,
                            color: AppColors.muted,
                          ),
                          SizedBox(width: 6.w),
                          Text(t.dateLabel, style: AppTextStyles.muted),
                          SizedBox(width: 12.w),
                          Icon(
                            Icons.access_time_rounded,
                            size: 14.r,
                            color: AppColors.muted,
                          ),
                          SizedBox(width: 6.w),
                          Expanded(
                            child: Text(
                              t.timeLabel,
                              style: AppTextStyles.muted,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
        ],
      ],
    );
  }
}

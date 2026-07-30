import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../task/domain/entities/task_entity.dart';
import 'today_task_tile.dart';

/// "Today Task" section: header row + list of [TodayTaskTile]s.
/// Accepts [TaskEntity] list directly from the dashboard state.
class TodayTaskSection extends StatelessWidget {
  final List<TaskEntity> tasks;
  final VoidCallback? onViewAll;

  const TodayTaskSection({
    super.key,
    required this.tasks,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ──────────────────────────────────────────────────
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today Task',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A1D2E),
                ),
              ),
              GestureDetector(
                onTap: onViewAll,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF5B6BE8),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 14.sp,
                      color: const Color(0xFF5B6BE8),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),

        // ── Task list ───────────────────────────────────────────────────────
        if (tasks.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
            child: Center(
              child: Text(
                'No tasks for today 🎉',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: 'Poppins',
                  color: const Color(0xFF9FA5C0),
                ),
              ),
            ),
          )
        else
          ...tasks.map((task) => TodayTaskTile(task: task)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../goal/domain/entities/goal_entity.dart';

/// Featured task card — maps [GoalEntity] to the design card.
/// Shows goal title as the featured task, uses [progress] from the dashboard,
/// and the goal colour via [GoalColorHelper].
class FeaturedGoalCard extends StatelessWidget {
  final GoalEntity goal;
  final double progress; // 0.0 – 1.0 from dashboard.progress
  final int completedTasks;
  final int totalTasks;
  final VoidCallback? onTap;

  const FeaturedGoalCard({
    super.key,
    required this.goal,
    required this.progress,
    required this.completedTasks,
    required this.totalTasks,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20.w),
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Category row ───────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  goal.goalName,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF9FA5C0),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Icon(
                  Icons.star_rounded,
                  color: const Color(0xFFFFC107),
                  size: 18.sp,
                ),
              ],
            ),
            SizedBox(height: 10.h),

            // ── Title ──────────────────────────────────────────────────────
            Text(
              goal.title,
              style: TextStyle(
                fontSize: 18.sp,
                color: const Color(0xFF1A1D2E),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            SizedBox(height: 10.h),

            // ── Goal status pill ───────────────────────────────────────────
            if (goal.description.isNotEmpty) ...[
              Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: const Color(0xFFFFC107),
                    size: 13.sp,
                  ),
                  SizedBox(width: 4.w),
                  Flexible(
                    child: Text(
                      goal.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: const Color(0xFF1A1D2E),
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
            ],

            // ── Progress area (only visible when totalTasks > 0) ───────────
            if (totalTasks > 0) ...[
              Row(
                children: [
                  _InfoPill(
                    icon: Icons.check_circle_outline_rounded,
                    label: '$completedTasks done',
                  ),
                  SizedBox(width: 16.w),
                  _InfoPill(
                    icon: Icons.pending_outlined,
                    label: '${totalTasks - completedTasks} pending',
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              // ── Segmented progress bar ─────────────────────────────────────
              _SegmentedProgressBar(percent: progress),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Private: info pill (icon + label) ────────────────────────────────────────
class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.sp, color: const Color(0xFF9FA5C0)),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: const Color(0xFF9FA5C0),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

// ── Private: 8-segment progress bar ──────────────────────────────────────────
class _SegmentedProgressBar extends StatelessWidget {
  final double percent;
  const _SegmentedProgressBar({required this.percent});

  static const int _total = 8;

  @override
  Widget build(BuildContext context) {
    final filled = (percent * _total).round().clamp(0, _total);
    final pct = (percent * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$pct%',
          style: TextStyle(
            fontSize: 13.sp,
            color: const Color(0xFF5B6BE8),
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 6.h),
        Row(
          children: List.generate(_total, (i) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < _total - 1 ? 4.w : 0),
                child: Container(
                  height: 7.h,
                  decoration: BoxDecoration(
                    color: i < filled
                        ? const Color(0xFF5B6BE8)
                        : const Color(0xFFE5E8F0),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// ── Extension to give GoalEntity a display category label ─────────────────────
extension _GoalDisplayExt on GoalEntity {
  String get goalName {
    if (isCompleted) return 'Completed Goal';
    return 'Current Goal';
  }
}

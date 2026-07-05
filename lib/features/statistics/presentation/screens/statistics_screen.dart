import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/badge_icon_button.dart';
import '../../../task_manager_ui/presentation/widgets/overview_grid.dart';
import '../../../tasks_home/domain/entities/on_progress_entity.dart';
import '../../../task_manager_ui/presentation/widgets/on_progress_card.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.only(bottom: 120.h),
          children: [
            SizedBox(height: 12.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hey, Jacob Jones!',
                          style: AppTextStyles.h2.copyWith(fontSize: 18.sp),
                        ),
                        SizedBox(height: 6.h),
                        Text('These are your stats today', style: AppTextStyles.muted),
                      ],
                    ),
                  ),
                  const BadgeIconButton(icon: Icons.lock_outline_rounded, showDot: false),
                  const BadgeIconButton(icon: Icons.notifications_none_rounded, showDot: true),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            const OverviewGrid(),
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(child: Text('Project Summary', style: AppTextStyles.h2)),
                  Icon(Icons.arrow_outward_rounded, size: 18.r, color: AppColors.muted),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: AppCard(
                child: SizedBox(
                  height: 120.h,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Summary',
                        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 10.h),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.bg,
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(color: AppColors.line),
                          ),
                          alignment: Alignment.center,
                          child: Text('Stats placeholder', style: AppTextStyles.muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(child: Text('On Progress', style: AppTextStyles.h2)),
                  Text('See All', style: AppTextStyles.muted.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: OnProgressCard(
                data: OnProgressEntity(
                  title: 'No active project',
                  description: 'Pull tasks on the Tasks tab to see progress.',
                  dateLabel: 'Today',
                  projectCount: 0,
                  taskCount: 0,
                  progress: 0,
                  isFeatured: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


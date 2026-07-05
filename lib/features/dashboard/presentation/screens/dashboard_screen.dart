import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/badge_icon_button.dart';
import '../../../task_manager_ui/presentation/widgets/date_selector.dart';
import '../../../task_manager_ui/presentation/widgets/overview_grid.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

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
                        Text('Dashboard', style: AppTextStyles.muted),
                        SizedBox(height: 6.h),
                        Row(
                          children: [
                            Text('April, 2025', style: AppTextStyles.h2),
                            SizedBox(width: 6.w),
                            Icon(Icons.keyboard_arrow_down_rounded, size: 18.r),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const BadgeIconButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    showDot: true,
                  ),
                  const BadgeIconButton(
                    icon: Icons.notifications_none_rounded,
                    showDot: true,
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            DateSelector(
              days: buildAprilDays(),
              selectedIndex: 0,
              onChanged: (_) {},
            ),
            SizedBox(height: 18.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text('Overview', style: AppTextStyles.h2),
            ),
            SizedBox(height: 12.h),
            const OverviewGrid(),
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(child: Text('Project Analytics', style: AppTextStyles.h2)),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'All',
                          style: AppTextStyles.chip.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18.r),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: AppCard(
                padding: EdgeInsets.all(16.w),
                child: SizedBox(
                  height: 120.h,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Analytics', style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                      SizedBox(height: 10.h),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.bg,
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(color: AppColors.line),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Chart placeholder',
                            style: AppTextStyles.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


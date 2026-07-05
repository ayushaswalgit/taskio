import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';

class OverviewGrid extends StatelessWidget {
  const OverviewGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final items = const [
      _OverviewCardData('Total Projects', '16', 'Increased 8 project from\nlast month'),
      _OverviewCardData('Ended Projects', '8', 'Increased 4 project from\nlast month'),
      _OverviewCardData('Running Projects', '4', 'Down 2 projects from\nlast month'),
      _OverviewCardData('Pending Projects', '2', 'Down 2 projects from\nlast month'),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 1.22,
      ),
      itemBuilder: (context, index) => _OverviewCard(data: items[index]),
    );
  }
}

class _OverviewCardData {
  const _OverviewCardData(this.title, this.value, this.note);
  final String title;
  final String value;
  final String note;
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.data});

  final _OverviewCardData data;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data.title,
                  style: AppTextStyles.muted.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
              Container(
                width: 26.r,
                height: 26.r,
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.arrow_outward_rounded,
                  size: 16.r,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            data.value,
            style: AppTextStyles.h1.copyWith(
              fontSize: 22.sp,
              color: AppColors.green,
            ),
          ),
          const Spacer(),
          Text(
            data.note,
            style: AppTextStyles.muted.copyWith(fontSize: 11.sp),
          ),
        ],
      ),
    );
  }
}


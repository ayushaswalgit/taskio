import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

class DateSelector extends StatelessWidget {
  const DateSelector({
    required this.days,
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  });

  final List<AppDay> days;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, __) => SizedBox(width: 10.w),
        itemBuilder: (context, index) {
          final d = days[index];
          final selected = index == selectedIndex;
          return InkWell(
            onTap: () => onChanged(index),
            borderRadius: BorderRadius.circular(16.r),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: 44.w,
              padding: EdgeInsets.symmetric(vertical: 8.h),
              decoration: BoxDecoration(
                color: selected ? AppColors.green : AppColors.card,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: selected ? AppColors.green : AppColors.line,
                ),
                boxShadow: selected
                    ? const [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 18,
                          offset: Offset(0, 10),
                        ),
                      ]
                    : const [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    d.weekday,
                    style: AppTextStyles.muted.copyWith(
                      fontSize: 11.sp,
                      color: selected ? Colors.white70 : AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    d.day,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 13.sp,
                      color: selected ? Colors.white : AppColors.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AppDay {
  const AppDay(this.weekday, this.day);

  final String weekday;
  final String day;
}

List<AppDay> buildAprilDays() {
  return const [
    AppDay('Fri', '11'),
    AppDay('Sat', '12'),
    AppDay('Sun', '13'),
    AppDay('Mon', '14'),
    AppDay('Tue', '15'),
    AppDay('Wed', '16'),
    AppDay('Thu', '17'),
  ];
}


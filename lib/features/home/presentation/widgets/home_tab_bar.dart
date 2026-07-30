import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/home_colors.dart';

/// Horizontally scrollable tab bar: In Progress | Weekly Task | Daily Task | Team
class HomeTabBar extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const HomeTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => SizedBox(width: 24.w),
        itemBuilder: (context, index) {
          final isSelected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onTabSelected(index),
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tabs[index],
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Poppins',
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected
                        ? HomeColors.primary
                        : HomeColors.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),
                // Underline indicator
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 2.5.h,
                  width: isSelected ? _labelWidth(tabs[index]) : 0,
                  decoration: BoxDecoration(
                    color: HomeColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Approximate underline width per label — keeps it proportional.
  double _labelWidth(String label) {
    return (label.length * 7.5).w.clamp(40.w, 120.w);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/home_colors.dart';

/// Bottom navigation with 4 items + a centered FAB.
/// Index mapping: 0=Home, 1=Tasks, 2=FAB(add), 3=Timer, 4=Profile
class CustomBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int>? onItemTapped;
  final VoidCallback? onFabTap;

  const CustomBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    this.onItemTapped,
    this.onFabTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // ── Nav items row ───────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: _HomeIcon(),
                isSelected: selectedIndex == 0,
                onTap: () => onItemTapped?.call(0),
              ),
              _NavItem(
                icon: Icon(Icons.edit_note_rounded,
                    size: 24.sp,
                    color: selectedIndex == 1
                        ? HomeColors.primary
                        : HomeColors.navIconInactive),
                isSelected: selectedIndex == 1,
                onTap: () => onItemTapped?.call(1),
              ),
              // Spacer for FAB
              SizedBox(width: 56.w),
              _NavItem(
                icon: Icon(Icons.pie_chart_outline_rounded,
                    size: 24.sp,
                    color: selectedIndex == 3
                        ? HomeColors.primary
                        : HomeColors.navIconInactive),
                isSelected: selectedIndex == 3,
                onTap: () => onItemTapped?.call(3),
              ),
              _NavItem(
                icon: Icon(Icons.person_outline_rounded,
                    size: 24.sp,
                    color: selectedIndex == 4
                        ? HomeColors.primary
                        : HomeColors.navIconInactive),
                isSelected: selectedIndex == 4,
                onTap: () => onItemTapped?.call(4),
              ),
            ],
          ),

          // ── Center FAB ──────────────────────────────────────────────────
          Positioned(
            top: -22.h,
            child: GestureDetector(
              onTap: onFabTap,
              child: Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: HomeColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: HomeColors.primary.withValues(alpha: 0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(Icons.add, color: Colors.white, size: 28.sp),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Private: nav item wrapper ─────────────────────────────────────────────────
class _NavItem extends StatelessWidget {
  final Widget icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 48.w,
        height: double.infinity,
        child: Center(child: icon),
      ),
    );
  }
}

// ── Private: custom pentagon/house home icon ──────────────────────────────────
class _HomeIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.home_outlined,
      size: 26.sp,
      color: HomeColors.navIconInactive,
    );
  }
}

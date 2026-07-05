import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/app_colors.dart';

class BadgeIconButton extends StatelessWidget {
  const BadgeIconButton({
    required this.icon,
    this.onPressed,
    this.showDot = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: onPressed,
          icon: Icon(icon, color: AppColors.text),
          splashRadius: 22.r,
        ),
        if (showDot)
          Positioned(
            right: 10.w,
            top: 10.h,
            child: Container(
              width: 8.r,
              height: 8.r,
              decoration: const BoxDecoration(
                color: AppColors.badge,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

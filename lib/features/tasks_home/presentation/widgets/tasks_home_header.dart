import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/badge_icon_button.dart';
import '../../../user/domain/entities/user_entity.dart';

/// Header isolated so only user/greeting changes trigger rebuilds.
class TasksHomeHeader extends StatelessWidget {
  const TasksHomeHeader({
    required this.user,
    required this.greeting,
    required this.subtitle,
    super.key,
  });

  final UserEntity user;
  final String greeting;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          _UserAvatar(user: user),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: AppTextStyles.h2.copyWith(fontSize: 18.sp),
                ),
                SizedBox(height: 6.h),
                Text(subtitle, style: AppTextStyles.muted),
              ],
            ),
          ),
          const BadgeIconButton(icon: Icons.lock_outline_rounded, showDot: false),
          const BadgeIconButton(icon: Icons.notifications_none_rounded, showDot: true),
        ],
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({required this.user});

  final UserEntity user;

  @override
  Widget build(BuildContext context) {
    final radius = 22.r;
    if (user.hasProfileImage) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.greenSoft,
        backgroundImage: NetworkImage(user.profileImageUrl),
        onBackgroundImageError: (_, __) {},
        child: user.profileImageUrl.isEmpty ? _initials() : null,
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.greenSoft,
      child: _initials(),
    );
  }

  Widget _initials() {
    return Text(
      user.initials,
      style: AppTextStyles.body.copyWith(
        color: AppColors.green,
        fontWeight: FontWeight.w800,
        fontSize: 14.sp,
      ),
    );
  }
}

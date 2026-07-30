import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../user/domain/entities/user_entity.dart';

class HomeHeaderWidget extends StatelessWidget {
  final UserEntity user;
  final bool hasNotification;
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationTap;

  const HomeHeaderWidget({
    super.key,
    required this.user,
    this.hasNotification = false,
    this.onSearchTap,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 0),
      child: Row(
        children: [
          _AvatarCircle(user: user),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF9FA5C0),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: const Color(0xFF1A1D2E),
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          _RoundedIconButton(
            icon: Icons.search_rounded,
            onTap: onSearchTap,
            hasBadge: false,
          ),
          SizedBox(width: 10.w),
          _RoundedIconButton(
            icon: Icons.notifications_none_rounded,
            onTap: onNotificationTap,
            hasBadge: hasNotification,
          ),
        ],
      ),
    );
  }
}


class _AvatarCircle extends StatelessWidget {
  final UserEntity user;
  const _AvatarCircle({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52.w,
      height: 52.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFE8EBF8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: user.hasProfileImage
          ? ClipOval(
              child: Image.network(
                user.profileImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _InitialsFallback(user: user),
              ),
            )
          : _InitialsFallback(user: user),
    );
  }
}

class _InitialsFallback extends StatelessWidget {
  final UserEntity user;
  const _InitialsFallback({required this.user});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        user.initials,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color:  AppColors.green,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }
}

// ── Icon button with optional badge ──────────────────────────────────────────
class _RoundedIconButton extends StatelessWidget {
  final IconData icon;
  final bool hasBadge;
  final VoidCallback? onTap;

  const _RoundedIconButton({
    required this.icon,
    required this.hasBadge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5E8F0), width: 1.2),
          color: Colors.white,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(
              child: Icon(icon, size: 20.sp, color: const Color(0xFF1A1D2E)),
            ),
            if (hasBadge)
              Positioned(
                top: 8.h,
                right: 8.w,
                child: Container(
                  width: 8.w,
                  height: 8.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF8C00),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

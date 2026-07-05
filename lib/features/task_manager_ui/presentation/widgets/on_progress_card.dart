import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../tasks_home/domain/entities/on_progress_entity.dart';

class OnProgressCard extends StatelessWidget {
  const OnProgressCard({
    required this.data,
    super.key,
  });

  final OnProgressEntity data;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.green,
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data.title,
                  style: AppTextStyles.h2.copyWith(
                    fontSize: 14.sp,
                    height: 1.25,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (data.isFeatured)
                Icon(Icons.star_rounded, color: Colors.yellow.shade200, size: 18.r),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              _Meta(icon: Icons.calendar_today_outlined, text: data.dateLabel),
              SizedBox(width: 12.w),
              _Meta(
                icon: Icons.folder_open_outlined,
                text: '${data.projectCount} Projects',
              ),
              SizedBox(width: 12.w),
              _Meta(
                icon: Icons.checklist_rounded,
                text: '${data.taskCount} Tasks',
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            data.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.muted.copyWith(
              color: Colors.white70,
              fontSize: 11.sp,
              height: 1.35,
            ),
          ),
          SizedBox(height: 12.h),
          if (data.taskCount > 0) ...[
            Text(
              '${data.progressPercent}%',
              style: AppTextStyles.muted.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 11.sp,
              ),
            ),
            SizedBox(height: 8.h),

            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: LinearProgressIndicator(
                value: data.progress.clamp(0.0, 1.0),
                minHeight: 8.h,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFFD1FAE5),
                ),
              ),
            ),
          ],
          Row(
            children: [
              const _AvatarStack(),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  'On Progress',
                  style: AppTextStyles.muted.copyWith(
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.r, color: Colors.white70),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.muted.copyWith(
                color: Colors.white70,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 26.r,
      width: 92.w,
      child: Stack(
        children: [
          _avatar(left: 0, color: const Color(0xFFFCA5A5)),
          _avatar(left: 18.w, color: const Color(0xFF93C5FD)),
          _avatar(left: 36.w, color: const Color(0xFFA7F3D0)),
          _avatar(left: 54.w, color: const Color(0xFFFDE68A)),
          Positioned(
            left: 72.w,
            child: Container(
              width: 26.r,
              height: 26.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(13.r),
                border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1),
              ),
              child: Text(
                '+4',
                style: AppTextStyles.muted.copyWith(
                  color: Colors.white,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar({required double left, required Color color}) {
    return Positioned(
      left: left,
      child: Container(
        width: 26.r,
        height: 26.r,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(13.r),
          border: Border.all(color: AppColors.green, width: 2),
        ),
      ),
    );
  }
}

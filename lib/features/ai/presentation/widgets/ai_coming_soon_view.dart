import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

class AiComingSoonView extends StatelessWidget {
  const AiComingSoonView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 12.h),
          // AI Header Icon Container
          Container(
            width: 90.r,
            height: 90.r,
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: AppColors.greenSoft,
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/ai.png',
              color: AppColors.green,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(height: 20.h),
          // Coming Soon Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.green.withValues(alpha: 0.24)),
            ),
            child: Text(
              'COMING SOON',
              style: AppTextStyles.muted.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.green,
                letterSpacing: 1.2,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          // Main Title
          Text(
            'FrameFlow AI',
            style: AppTextStyles.h1.copyWith(
              fontSize: 26.sp,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10.h),
          // Description
          Text(
            'Your intelligent productivity assistant is on the way.',
            style: AppTextStyles.body.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          // Secondary Description
          Text(
            'Soon you\'ll be able to plan smarter, organize tasks, and get AI-powered suggestions.',
            style: AppTextStyles.muted.copyWith(
              fontSize: 13.sp,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 32.h),
          // Feature Preview Cards Section
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'UPCOMING FEATURES',
              style: AppTextStyles.muted.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          const _PreviewFeatureCard(
            icon: Icons.auto_awesome_rounded,
            title: 'Smart task planning',
            description: 'Break down complex goals into actionable tasks automatically.',
          ),
          SizedBox(height: 10.h),
          const _PreviewFeatureCard(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Goal suggestions',
            description: 'Receive personalized goal recommendations based on your progress.',
          ),
          SizedBox(height: 10.h),
          const _PreviewFeatureCard(
            icon: Icons.insights_rounded,
            title: 'Productivity insights',
            description: 'Analyze completion trends and optimize your daily workflow.',
          ),
          SizedBox(height: 36.h),
          // Stay Tuned Footer
          Text(
            'Stay tuned ✨',
            style: AppTextStyles.muted.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.green,
            ),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

class _PreviewFeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _PreviewFeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: AppColors.greenSoft,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              icon,
              color: AppColors.green,
              size: 22.r,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: AppTextStyles.muted.copyWith(
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

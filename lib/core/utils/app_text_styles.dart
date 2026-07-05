import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get h1 => TextStyle(
        fontSize: 22.sp,
        height: 1.1,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      );

  static TextStyle get h2 => TextStyle(
        fontSize: 16.sp,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      );

  static TextStyle get body => TextStyle(
        fontSize: 13.sp,
        height: 1.35,
        fontWeight: FontWeight.w500,
        color: AppColors.text,
      );

  static TextStyle get muted => TextStyle(
        fontSize: 12.sp,
        height: 1.3,
        fontWeight: FontWeight.w500,
        color: AppColors.muted,
      );

  static TextStyle get chip => TextStyle(
        fontSize: 12.sp,
        height: 1.0,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      );
}

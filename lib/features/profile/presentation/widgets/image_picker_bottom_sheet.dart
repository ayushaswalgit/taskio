import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

class ImagePickerBottomSheet extends StatelessWidget {
  const ImagePickerBottomSheet({
    this.onCameraTap,
    this.onGalleryTap,
    super.key,
  });

  final VoidCallback? onCameraTap;
  final VoidCallback? onGalleryTap;

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onCameraTap,
    VoidCallback? onGalleryTap,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => ImagePickerBottomSheet(
        onCameraTap: onCameraTap,
        onGalleryTap: onGalleryTap,
      ),
    );
  }

  void _handleCameraTap(BuildContext context) {
    Navigator.pop(context);

    onCameraTap?.call();
  }

  void _handleGalleryTap(BuildContext context) {
    Navigator.pop(context);
    // TODO: Connect gallery image picker.
    onGalleryTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(99.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'Choose Profile Photo',
              style: AppTextStyles.h1,
            ),
            SizedBox(height: 12.h),
            _PickerTile(
              icon: Icons.photo_camera_outlined,
              label: 'Camera',
              onTap: () => _handleCameraTap(context),
            ),
            Divider(height: 1, color: AppColors.line),
            _PickerTile(
              icon: Icons.photo_outlined,
              label: 'Gallery',
              onTap: () => _handleGalleryTap(context),
            ),
            SizedBox(height: 8.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.muted,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Cancel',
                  style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
      leading: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          color: AppColors.greenSoft,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(icon, color: AppColors.green, size: 22.r),
      ),
      title: Text(
        label,
        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: 22.r),
    );
  }
}

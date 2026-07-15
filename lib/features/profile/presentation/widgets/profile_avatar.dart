import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import 'profile_edit_button.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.initials,
    this.imageUrl,
    this.radius = 28,
    this.showEditBadge = false,
    this.onEditBadgeTap,
    this.imageFile,
    super.key,
  });

  final String initials;
  final String? imageUrl;
  final double radius;
  final bool showEditBadge;
  final VoidCallback? onEditBadgeTap;

  final File? imageFile;

  bool get _hasImage => imageUrl != null && imageUrl!.trim().isNotEmpty;

  bool get _hasLocalImage => imageFile != null;
  bool get _hasNetworkImage =>
      imageUrl != null && imageUrl!.trim().isNotEmpty;


  @override
  Widget build(BuildContext context) {

    ImageProvider? imageProvider;

    if (imageFile != null) {
      imageProvider = FileImage(imageFile!);
    } else if (_hasImage) {
      imageProvider = NetworkImage(imageUrl!);
    }

    final avatar = CircleAvatar(
      radius: radius.r,
      backgroundColor: AppColors.greenSoft,
      backgroundImage: imageProvider,
      child:  (_hasLocalImage || _hasNetworkImage)
          ? null: Text(
              initials,
              style: AppTextStyles.body.copyWith(
                fontSize: (radius * 0.42).sp,
                color: AppColors.green,
                fontWeight: FontWeight.w800,
              ),
            ),
    );

    if (!showEditBadge) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: -2.w,
          bottom: -2.h,
          child: ProfileEditButton(
            onPressed: onEditBadgeTap ?? () {},
          ),
        ),
      ],
    );
  }
}

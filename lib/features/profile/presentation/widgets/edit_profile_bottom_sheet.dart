import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:frameflow/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:frameflow/features/profile/presentation/cubit/profile_state.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../user/domain/entities/user_entity.dart';
import 'image_picker_bottom_sheet.dart';
import 'profile_avatar.dart';

class EditProfileBottomSheet extends StatefulWidget {
  const EditProfileBottomSheet({
    required this.user,
    super.key,
  });

  final UserEntity user;

  static Future<void> show(BuildContext context, {required UserEntity user}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => EditProfileBottomSheet(user: user),
    );
  }

  @override
  State<EditProfileBottomSheet> createState() => _EditProfileBottomSheetState();
}

class _EditProfileBottomSheetState extends State<EditProfileBottomSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final ProfileCubit _profileCubit;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);

    _profileCubit = context.read<ProfileCubit>();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _openImagePicker() {
    ImagePickerBottomSheet.show(context, onCameraTap: () {
      _profileCubit.pickProfileImage(ImageSource.camera);
    }, onGalleryTap: () {
      _profileCubit.pickProfileImage(ImageSource.gallery);
    });
  }

  void _onSave() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return BlocBuilder<ProfileCubit, ProfileState>(
  builder: (context, state) {
    print(' ye hai dehko ${state.selectedProfileImage?.path}');

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          top: 12.h,
          bottom: bottomInset + 20.h,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                'Edit Profile',
                textAlign: TextAlign.center,
                style: AppTextStyles.h1,
              ),
              SizedBox(height: 24.h),
              Center(
                  child: Stack(
                children: [
                  ProfileAvatar(
                    radius: 52.r,
                    initials: widget.user.initials,
                    imageUrl: widget.user.profileImageUrl,
                    imageFile: state.selectedProfileImage != null
                        ? File(state.selectedProfileImage!.path)
                        : null,
                  ),
                  state.selectedProfileImage != null
                      ? Positioned(
                          top: 0,
                          right: 10.w,
                          child: GestureDetector(
                              onTap: () {
                                _profileCubit.removeImage();
                              },
                              child: Icon(Icons.close)))
                      : SizedBox.shrink()
                ],
              )),
              SizedBox(height: 12.h),
              Center(
                child: TextButton(
                  onPressed: _openImagePicker,
                  child: Text(
                    'Change Photo',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              AppTextField(
                controller: _nameController,
                label: 'Full Name',
                hintText: 'Enter your full name',
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 16.h),
              AppTextField(
                controller: _emailController,
                label: 'Email',
                hintText: 'Email address',
                readOnly: true,
              ),
              SizedBox(height: 24.h),
              PrimaryButton(
                label: 'Save Changes',
                onPressed: _onSave,
              ),
            ],
          ),
        ),
      ),
    );
  },
);
  }
}

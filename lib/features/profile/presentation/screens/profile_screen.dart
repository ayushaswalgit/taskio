import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/notification_model.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/edit_profile_bottom_sheet.dart';
import '../widgets/guest_profile_banner.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_edit_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<AuthCubit>().state.isAuthenticated) {
        context.read<ProfileCubit>().load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        heroTag: 'profile_fab',
        onPressed: () async {
          await NotificationService.instance.show(
            NotificationModel(
              id: 1,
              title: 'Hello Bro 👋',
              body: 'Ye meri first notification hai!',
            ),
          );
        },
      ),
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, authState) {
            if (authState.isAuthenticated) {
              context.read<ProfileCubit>().load();
            } else if (!authState.isAuthenticated) {
              context.read<ProfileCubit>().clear();
            }
          },
          builder: (context, authState) {
            if (!authState.isAuthenticated) {
              return const GuestProfileBanner();
            }

            return BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                final user = state.user;
                return ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 120.h),
                  children: [
                    Text('Profile', style: AppTextStyles.h1),
                    SizedBox(height: 6.h),
                    Text('Manage your account', style: AppTextStyles.muted),
                    if (user.role.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(user.role, style: AppTextStyles.muted),
                    ],
                    SizedBox(height: 20.h),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AppCard(
                          child: Row(
                            children: [
                              ProfileAvatar(
                                initials: user.initials,
                                imageUrl: user.hasProfileImage ? user.profileImageUrl : null,
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.name.isEmpty ? 'User' : user.name,
                                      style: AppTextStyles.h2,
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      user.email.isEmpty ? '—' : user.email,
                                      style: AppTextStyles.muted,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 36.w),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 10.h,
                          right: 10.w,
                          child: ProfileEditButton(
                            onPressed: () => EditProfileBottomSheet.show(
                              context,
                              user: user,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    AppCard(
                      child: Column(
                        children: [
                          _SettingsTile(
                            icon: Icons.notifications_none_rounded,
                            label: 'Notifications',
                            onTap: () {},
                          ),
                          Divider(height: 1, color: AppColors.line),
                          _SettingsTile(
                            icon: Icons.lock_outline_rounded,
                            label: 'Security',
                            onTap: () {},
                          ),
                          Divider(height: 1, color: AppColors.line),
                          _SettingsTile(
                            icon: Icons.help_outline_rounded,
                            label: 'Help & support',
                            onTap: () {},
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    SizedBox(
                      width: double.infinity,
                      height: 48.h,
                      child: FilledButton.icon(
                        onPressed: () async {
                          await context.read<AuthCubit>().logout();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Logout'),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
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
      leading: Icon(icon, color: AppColors.green),
      title: Text(label, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
      trailing: Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: 22.r),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../shell/presentation/screens/main_shell_scaffold.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<AuthCubit>();
      if (cubit.state.status == AuthStatus.checking) {
        cubit.checkAuthStatus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      // Fire once: when the auth check finishes (isChecking → not isChecking).
      listenWhen: (previous, current) =>
          previous.isChecking && !current.isChecking,
      listener: (context, state) {
        // Always enter the main shell.
        // AuthCubit now holds the correct state (authenticated / unauthenticated)
        // so the rest of the app (e.g. Profile tab) can react to it.
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const MainShellScaffold()),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72.r,
                height: 72.r,
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(22.r),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 24,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: Icon(Icons.task_alt_rounded, color: Colors.white, size: 36.r),
              ),
              SizedBox(height: 18.h),
              Text('Taskio', style: AppTextStyles.h1),
              SizedBox(height: 8.h),
              Text('Task management', style: AppTextStyles.muted),
              SizedBox(height: 28.h),
              SizedBox(
                width: 28.r,
                height: 28.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
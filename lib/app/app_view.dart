import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../features/goal/presentation/cubit/goal_cubit.dart';
import '../features/home/presentation/cubit/home_cubit.dart';
import '../features/splash/presentation/screens/splash_screen.dart';
import '../features/sync/presentation/cubit/sync_cubit.dart';
import '../features/sync/presentation/cubit/sync_state.dart';
import '../features/task/presentation/cubit/task_cubit.dart';
import '../features/tasks_home/presentation/cubit/tasks_home_cubit.dart';

class AppView extends StatelessWidget {
  const AppView({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, _) => BlocListener<SyncCubit, SyncState>(
        listenWhen: (previous, current) =>
            previous.status == SyncStatus.inProgress &&
            current.status == SyncStatus.success,
        listener: (context, state) {
          context.read<GoalCubit>().loadGoals();
          context.read<TaskCubit>().loadTasks();
          context.read<HomeCubit>().loadDashboard();
          context.read<TasksHomeCubit>().load();
        },
        child: MaterialApp(
          title: 'Taskio',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F7D57)),
            scaffoldBackgroundColor: const Color(0xFFF7F8FA),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          home: const SplashScreen(),
        ),
      ),
    );
  }
}

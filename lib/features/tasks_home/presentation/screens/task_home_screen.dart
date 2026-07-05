import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../task_manager_ui/presentation/widgets/category_tabs.dart';
import '../../../task_manager_ui/presentation/widgets/on_progress_card.dart';
import '../../../task_manager_ui/presentation/widgets/task_today_list.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../../domain/entities/on_progress_entity.dart';
import '../../domain/entities/task_today_entity.dart';
import '../cubit/tasks_home_cubit.dart';
import '../cubit/tasks_home_state.dart';
import '../widgets/tasks_home_header.dart';

class TaskHomeScreen extends StatefulWidget {
  const TaskHomeScreen({super.key});

  @override
  State<TaskHomeScreen> createState() => _TaskHomeScreenState();
}

class _TaskHomeScreenState extends State<TaskHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TasksHomeCubit>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocConsumer<TasksHomeCubit, TasksHomeState>(
          listenWhen: (prev, curr) =>
              curr.isError && curr.errorMessage != prev.errorMessage,
          listener: (context, state) {
            if (state.errorMessage.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.errorMessage.replaceFirst('Exception: ', ''),
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.isLoading && !state.isSuccess) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.green),
              );
            }

            return RefreshIndicator(
              color: AppColors.green,
              onRefresh: () => context.read<TasksHomeCubit>().load(),
              child: ListView(
                padding: EdgeInsets.only(bottom: 120.h),
                children: [
                  SizedBox(height: 12.h),
                  BlocSelector<TasksHomeCubit, TasksHomeState, _HeaderVm>(
                    selector: (s) => _HeaderVm(
                      user: s.user,
                      greeting: s.greeting,
                      subtitle: s.pendingSubtitle,
                    ),
                    builder: (context, vm) {
                      return TasksHomeHeader(
                        user: vm.user,
                        greeting: vm.greeting,
                        subtitle: vm.subtitle,
                      );
                    },
                  ),
                  SizedBox(height: 10.h),
                  BlocSelector<TasksHomeCubit, TasksHomeState, _CategoryVm>(
                    selector: (s) => _CategoryVm(
                      labels: s.categoryLabels,
                      index: s.categoryIndex,
                    ),
                    builder: (context, vm) {
                      return CategoryTabs(
                        items: vm.labels,
                        selectedIndex: vm.index,
                        onChanged: context.read<TasksHomeCubit>().setCategory,
                      );
                    },
                  ),
                  SizedBox(height: 16.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      children: [
                        Expanded(child: Text('On Progress', style: AppTextStyles.h2)),
                        Text(
                          'See All',
                          style: AppTextStyles.muted.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: BlocSelector<TasksHomeCubit, TasksHomeState, OnProgressEntity>(
                      selector: (s) => s.onProgress,
                      builder: (context, onProgress) {
                        return OnProgressCard(data: onProgress);
                      },
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      children: [
                        Expanded(child: Text('Task Today', style: AppTextStyles.h2)),
                        Text(
                          'See All',
                          style: AppTextStyles.muted.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: BlocSelector<TasksHomeCubit, TasksHomeState, List<TaskTodayEntity>>(
                      selector: (s) => s.todayTasks,
                      builder: (context, tasks) {
                        return TaskTodayList(tasks: tasks);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// View-model for [BlocSelector] — only rebuild header when these fields change.
class _HeaderVm {
  const _HeaderVm({
    required this.user,
    required this.greeting,
    required this.subtitle,
  });

  final UserEntity user;
  final String greeting;
  final String subtitle;

  @override
  bool operator ==(Object other) {
    return other is _HeaderVm &&
        other.user == user &&
        other.greeting == greeting &&
        other.subtitle == subtitle;
  }

  @override
  int get hashCode => Object.hash(user, greeting, subtitle);
}

class _CategoryVm {
  const _CategoryVm({required this.labels, required this.index});

  final List<String> labels;
  final int index;

  @override
  bool operator ==(Object other) {
    return other is _CategoryVm &&
        other.index == index &&
        _listEquals(other.labels, labels);
  }

  @override
  int get hashCode => Object.hash(Object.hashAll(labels), index);
}

bool _listEquals(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

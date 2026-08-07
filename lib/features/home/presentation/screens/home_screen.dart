import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:frameflow/core/widgets/custom_scaffold.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../goal/presentation/screens/goal_details_screen.dart';
import '../../../goal/presentation/screens/goal_list_screen.dart';
import '../../../task/domain/entities/due_date_category.dart';
import '../../../task/domain/entities/task_entity.dart';
import '../../../task/presentation/cubit/task_cubit.dart';
import '../../../task/presentation/screens/all_tasks_screen.dart';
import '../cubit/home_cubit.dart';
import '../../domain/entities/home_dashboard_entity.dart';
import '../widgets/featured_task_card.dart';
import '../widgets/home_header.dart';
import '../widgets/home_section_header.dart';
import '../widgets/today_task_tile.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onSearchTap;
  const HomeScreen({super.key, this.onSearchTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTabIndex = 0;

  static const List<String> _tabs = [
    'Today',
    'Upcoming',
    'Overdue',
    'Completed',
    'No Due Date',
  ];

  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadDashboard();
  }

  List<TaskEntity> _getFilteredTasks(List<TaskEntity> allTasks) {
    switch (_selectedTabIndex) {
      case 0:
        return allTasks.where((t) => t.dueDateCategory == DueDateCategory.today).toList();
      case 1:
        return allTasks.where((t) => t.dueDateCategory == DueDateCategory.upcoming).toList();
      case 2:
        return allTasks.where((t) => t.dueDateCategory == DueDateCategory.overdue).toList();
      case 3:
        return allTasks.where((t) => t.dueDateCategory == DueDateCategory.completed).toList();
      case 4:
        return allTasks.where((t) => t.dueDateCategory == DueDateCategory.noDueDate).toList();
      default:
        return allTasks;
    }
  }

  String _getEmptyStateMessage() {
    switch (_selectedTabIndex) {
      case 0:
        return 'No tasks scheduled for today 🎉';
      case 1:
        return 'No upcoming tasks';
      case 2:
        return 'No overdue tasks 🎉';
      case 3:
        return 'No completed tasks yet';
      case 4:
        return 'No unscheduled tasks';
      default:
        return 'No tasks found';
    }
  }

  Future<void> _toggleTask(int taskId) async {
    await context.read<TaskCubit>().toggleTaskCompletion(taskId);
    if (mounted) {
      await context.read<HomeCubit>().loadDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeCubit, HomeState>(
      listener: (_, __) {},
      builder: (context, state) {
        if (state.isLoading && state.dashboard == null) {
          return const CustomScaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (state.status == HomeStatus.error) {
          return CustomScaffold(
            body: Center(
              child: Text(state.errorMessage),
            ),
          );
        }

        final dashboard = state.dashboard;

        if (dashboard == null) {
          return const CustomScaffold(
            body: Center(
              child: Text("No Data"),
            ),
          );
        }

        final filteredTasks = _getFilteredTasks(dashboard.todayTasks);

        return CustomScaffold(
          topSafeArea: true,
          backgroundColor: const Color(0xFFF4F6FB),
          body: RefreshIndicator(
            onRefresh: () => context.read<HomeCubit>().loadDashboard(),
            child: ListView(
              padding: EdgeInsets.only(bottom: 24.h),
              children: [
                // 1. Home Header
                HomeHeaderWidget(
                  user: dashboard.user,
                  hasNotification: true,
                  onSearchTap: widget.onSearchTap,
                  onNotificationTap: () {},
                ),
                SizedBox(height: 16.h),

                // 2. Task Statistics Overview
                _TaskStatsOverview(dashboard: dashboard),
                SizedBox(height: 16.h),

                // 3. Goals Section
                HomeSectionHeader(
                  title: 'Goals',
                  onViewAll: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GoalListScreen(),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),

                if (dashboard.currentGoal != null)
                  FeaturedGoalCard(
                    goal: dashboard.currentGoal!,
                    progress: dashboard.goalProgress,
                    completedTasks: dashboard.goalCompletedTasks,
                    totalTasks: dashboard.goalTotalTasks,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GoalDetailsScreen(
                          goal: dashboard.currentGoal!,
                        ),
                      ),
                    ),
                  )
                else
                  _NoGoalCard(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GoalListScreen(),
                      ),
                    ),
                  ),
                SizedBox(height: 20.h),

                // 4. Home Task Tabs
                _HomeTabBar(
                  tabs: _tabs,
                  selectedIndex: _selectedTabIndex,
                  onTabSelected: (i) => setState(() => _selectedTabIndex = i),
                ),
                SizedBox(height: 20.h),

                // 5. Tasks Section Header + View All
                HomeSectionHeader(
                  title: 'Tasks',
                  onViewAll: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AllTasksScreen(),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),

                // 6. Selected Tab Task Content
                if (filteredTasks.isEmpty)
                  _EmptyStateWidget(message: _getEmptyStateMessage())
                else
                  ...filteredTasks.map(
                    (task) => TodayTaskTile(
                      task: task,
                      onToggle: () => _toggleTask(task.id),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TaskStatsOverview extends StatelessWidget {
  final HomeDashboardEntity dashboard;

  const _TaskStatsOverview({required this.dashboard});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overview',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1D2E),
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Today',
                    count: dashboard.todayCount,
                    color: AppColors.green,
                    icon: Icons.today_rounded,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _StatCard(
                    title: 'Upcoming',
                    count: dashboard.upcomingCount,
                    color: const Color(0xFF5B6BE8),
                    icon: Icons.upcoming_rounded,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _StatCard(
                    title: 'Overdue',
                    count: dashboard.overdueCount,
                    color: const Color(0xFFE53935),
                    icon: Icons.warning_amber_rounded,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _StatCard(
                    title: 'Done',
                    count: dashboard.completedCount,
                    color: const Color(0xFF43A047),
                    icon: Icons.task_alt_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18.sp),
          SizedBox(height: 4.h),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 16.sp,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.sp,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              color: const Color(0xFF7A8099),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeTabBar extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const _HomeTabBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => SizedBox(width: 20.w),
        itemBuilder: (context, i) {
          final selected = i == selectedIndex;
          return GestureDetector(
            onTap: () => onTabSelected(i),
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tabs[i],
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Poppins',
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected
                        ? AppColors.green
                        : const Color(0xFF9FA5C0),
                  ),
                ),
                SizedBox(height: 4.h),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 2.5.h,
                  width: selected
                      ? (tabs[i].length * 7.5).w.clamp(35.w, 100.w)
                      : 0,
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NoGoalCard extends StatelessWidget {
  final VoidCallback? onTap;
  const _NoGoalCard({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20.w),
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF0FD),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.add_task_rounded,
                color: const Color(0xFF5B6BE8),
                size: 24.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No current goal',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1D2E),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Tap to set a goal and get started',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF9FA5C0),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14.sp,
              color: const Color(0xFF9FA5C0),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateWidget extends StatelessWidget {
  final String message;

  const _EmptyStateWidget({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            fontSize: 14.sp,
            fontFamily: 'Poppins',
            color: const Color(0xFF9FA5C0),
          ),
        ),
      ),
    );
  }
}

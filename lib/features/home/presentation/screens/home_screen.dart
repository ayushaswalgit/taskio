import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:frameflow/core/widgets/custom_scaffold.dart';

import '../../../../core/models/notification_model.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../goal/presentation/screens/goal_details_screen.dart';
import '../../../goal/presentation/screens/goal_list_screen.dart';
import '../../../task/domain/entities/task_entity.dart';
import '../../../task/presentation/cubit/task_cubit.dart';
import '../../../task/presentation/screens/all_tasks_screen.dart';
import '../cubit/home_cubit.dart';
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
    'In Progress',
    'Weekly Task',
    'Daily Task',
    'Team',
  ];

  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadDashboard();
  }

  List<TaskEntity> _getFilteredTasks(List<TaskEntity> allTasks) {
    final now = DateTime.now();
    switch (_selectedTabIndex) {
      case 0:
        return allTasks.where((t) => !t.isCompleted).toList();
      case 1:
        return allTasks.where((t) {
          if (t.dueDate == null) return true;
          return _isSameWeek(t.dueDate!, now);
        }).toList();
      case 2:
        return allTasks.where((t) {
          if (t.dueDate == null) return !t.isCompleted;
          return _isSameDay(t.dueDate!, now);
        }).toList();
      case 3:
        return const [];
      default:
        return allTasks;
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isSameWeek(DateTime a, DateTime b) {
    final start = b.subtract(Duration(days: b.weekday - 1));
    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = startDate.add(const Duration(days: 7));
    final checkDate = DateTime(a.year, a.month, a.day);
    return !checkDate.isBefore(startDate) && checkDate.isBefore(endDate);
  }

  String _getEmptyStateMessage() {
    switch (_selectedTabIndex) {
      case 0:
        return 'No tasks in progress';
      case 1:
        return 'No weekly tasks yet';
      case 2:
        return 'No tasks for today';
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
          /*floatingActionButton: FloatingActionButton(
            heroTag: 'home_fab',
            backgroundColor: AppColors.green,
            onPressed: () async {
              await NotificationService.instance.show(
                NotificationModel(
                  id: 1,
                  title: 'Hello Bro 👋',
                  body: 'Notification trigger test',
                ),
              );
            },
            child: const Icon(Icons.add, color: Colors.white),
          ),*/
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
                if (_selectedTabIndex == 3)
                  const _TeamGuestCard()
                else if (filteredTasks.isEmpty)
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
        separatorBuilder: (_, __) => SizedBox(width: 24.w),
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
                      ? (tabs[i].length * 7.5).w.clamp(40.w, 120.w)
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

/// Shown when no current goal exists — prompts user to add a goal.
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

/// Lightweight contextual empty state widget.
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

class _TeamGuestCard extends StatelessWidget {
  const _TeamGuestCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.groups_rounded, size: 40.r, color: AppColors.green),
          SizedBox(height: 10.h),
          Text(
            'Team Workspace',
            style: TextStyle(
              fontSize: 16.sp,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1D2E),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Team collaboration tasks require an active team account.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              fontFamily: 'Poppins',
              color: const Color(0xFF9FA5C0),
            ),
          ),
        ],
      ),
    );
  }
}

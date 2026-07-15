import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:frameflow/core/widgets/custom_scaffold.dart';

import '../../../../core/models/notification_model.dart';
import '../../../../core/services/notification_service.dart';
import '../../../goal/domain/entities/goal_entity.dart';
import '../../../goal/presentation/screens/goal_details_screen.dart';
import '../../../goal/presentation/screens/goal_list_screen.dart';
import '../../../task/domain/entities/task_entity.dart';
import '../../../task/presentation/screens/all_tasks_screen.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../cubit/home_cubit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().loadDashboard();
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

        return CustomScaffold(floatingActionButton:
            FloatingActionButton(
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
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () => context.read<HomeCubit>().loadDashboard(),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _HomeHeader(user: dashboard.user),
                  const SizedBox(height: 25),
                  GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GoalDetailsScreen(
                              goal: dashboard.currentGoal!,
                            ),
                          ),
                        );
                      },
                      child: _CurrentGoalCard(goal: dashboard.currentGoal)),
                  const SizedBox(height: 25),
                  _TodayProgressCard(
                    progress: dashboard.progress,
                    completed: dashboard.completedTasks,
                    total: dashboard.todayTasks.length,
                  ),
                  const SizedBox(height: 25),
                  _TodayTaskSection(
                    tasks: dashboard.todayTasks.take(5).toList(growable: false),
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

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.user,
  });

  final UserEntity user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            user.name[0].toUpperCase(),
          ),
        ),
        title: const Text("Welcome"),
        subtitle: Text(user.name),
      ),
    );
  }
}

class _CurrentGoalCard extends StatelessWidget {
  const _CurrentGoalCard({
    required this.goal,
  });

  final GoalEntity? goal;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "New Goal",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GoalListScreen(),
                  ),
                );
              },
              child: const Text("See All"),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              goal?.title ?? "No Current Goal",
            ),
          ),
        ),
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.progress,
    required this.completed,
    required this.total,
  });

  final double progress;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Today's Progress"),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
            ),
            const SizedBox(height: 10),
            Text(
              "$completed / $total Completed",
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayTaskSection extends StatelessWidget {
  const _TodayTaskSection({
    required this.tasks,
  });

  final List<TaskEntity> tasks;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Today's Tasks",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const AllTasksScreen(),
                  ),
                );
              },
              child: const Text('See All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (tasks.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  "No Tasks",
                ),
              ),
            ),
          )
        else
          ...tasks.map(
            (task) => Card(
              child: ListTile(
                leading: Icon(
                  task.isCompleted ? Icons.check_circle : Icons.circle_outlined,
                ),
                title: Text(task.title),
                subtitle: Text(task.description),
              ),
            ),
          ),
      ],
    );
  }
}

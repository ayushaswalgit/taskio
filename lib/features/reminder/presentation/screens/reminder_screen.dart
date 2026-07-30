import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/reminder_entity.dart';
import '../cubit/reminder_cubit.dart';
import '../cubit/reminder_state.dart';
import '../widgets/add_reminder_screen.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReminderCubit>().loadReminders();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: FloatingActionButton(
        heroTag: 'reminder_fab',
        backgroundColor: AppColors.green,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddReminderScreen(),
            ),
          );
        },
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),

              Text(
                "Reminders",
                style: AppTextStyles.h1,
              ),

              SizedBox(height: 4.h),

              Text(
                "Never miss your important tasks.",
                style: AppTextStyles.muted,
              ),

              SizedBox(height: 20.h),

              Expanded(
                child: BlocBuilder<ReminderCubit, ReminderState>(
                  builder: (context, state) {
                    print("[REMINDER_DEBUG] 11. ReminderScreen BlocBuilder rebuild triggered: isLoading=${state.isLoading}, remindersCount=${state.reminders.length}, error=${state.errorMessage}");
                    if (state.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (state.reminders.isEmpty) {
                      return const Center(
                        child: Text("No reminders found"),
                      );
                    }

                    return ListView.separated(
                      itemCount: state.reminders.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        return ReminderCard(
                          reminder: state.reminders[index],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReminderCard extends StatelessWidget {
  final ReminderEntity reminder;
  const ReminderCard({super.key, required this.reminder,});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(14.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.notifications_active_rounded,
                  color: AppColors.green,
                  size: 22.sp,
                ),

                SizedBox(width: 10.w),

                Expanded(
                  child: Text(
                    reminder.title,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                Text(
                  TimeOfDay.fromDateTime(
                    reminder.reminderTime,
                  ).format(context),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            SizedBox(height: 10.h),

            Text(
              reminder.description,
              style: AppTextStyles.muted,
            ),

            SizedBox(height: 14.h),

            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16.sp,
                  color: AppColors.muted,
                ),

                SizedBox(width: 6.w),

                Text(
                  "${reminder.reminderTime.day}/${reminder.reminderTime.month}/${reminder.reminderTime.year}",
                  style: AppTextStyles.muted,
                ),

                const Spacer(),

                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(.12),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    reminder.isCompleted
                        ? "Completed"
                        : "Pending",
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.green,
                      fontWeight: FontWeight.w600,
                    ),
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
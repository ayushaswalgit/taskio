import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/services/notification_service.dart';
import 'features/goal/data/models/goal_hive_model.dart';
import 'features/reminder/data/models/reminder_model.dart';
import 'features/sync/enums/sync_action.dart';
import 'features/task/data/models/subtask_hive_model.dart';
import 'features/task/data/models/task_hive_model.dart';
import 'features/user/data/models/user_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(ReminderModelAdapter());
  Hive.registerAdapter(GoalHiveModelAdapter());
  Hive.registerAdapter(TaskHiveModelAdapter());
  Hive.registerAdapter(SyncActionAdapter());
  Hive.registerAdapter(SubtaskHiveModelAdapter());
  await Hive.openBox<UserModel>('userBox');
  await Hive.openBox<ReminderModel>('reminders');
  await Hive.openBox<GoalHiveModel>('goals');
  final taskBox = await Hive.openBox<TaskHiveModel>('tasks');
  await Hive.openBox<SubtaskHiveModel>('subtasks');

  // Initialize NotificationService and reschedule all valid local task notifications on startup
  final notificationService = NotificationService.instance;
  await notificationService.initialize();
  await notificationService.rescheduleAllTasksFromHive(taskBox);

  runApp(const FrameFlowApp());
}

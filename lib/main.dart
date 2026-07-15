import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/services/notification_service.dart';
import 'features/reminder/data/models/reminder_model.dart';
import 'features/user/data/models/user_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(UserModelAdapter());
  await Hive.openBox<UserModel>('userBox');
  await Hive.openBox<ReminderModel>('reminders');
  await NotificationService.instance.initialize();

  runApp(const FrameFlowApp());
}

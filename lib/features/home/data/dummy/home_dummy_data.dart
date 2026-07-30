import '../models/challenge_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';

/// All dummy data used by the Home Screen.
/// Replace with Cubit/repository calls without touching widget code.
class HomeDummyData {
  HomeDummyData._();

  // ── User ─────────────────────────────────────────────────────────────────
  static const UserModel currentUser = UserModel(
    name: 'Akshay Rajput',
    avatarPath: 'assets/images/avatar_placeholder.png',
    hasNotification: true,
  );

  // ── Tab labels ────────────────────────────────────────────────────────────
  static const List<String> tabLabels = [
    'In Progress',
    'Weekly Task',
    'Daily Task',
    'Team',
  ];

  // ── Featured / In-Progress task ───────────────────────────────────────────
  static final TaskModel featuredTask = TaskModel(
    id: 'task_001',
    title: 'Design for dashboard project management',
    category: 'Morning Task',
    date: DateTime(2024, 7, 31),
    duration: '4 Hours',
    breakDuration: '20 min break',
    progressPercent: 0.80,
    startTime: '09:00AM',
    endTime: '01:00PM',
    status: TaskStatus.inProgress,
    isStarred: true,
  );

  // ── Daily Challenge ───────────────────────────────────────────────────────
  static const ChallengeModel dailyChallenge = ChallengeModel(
    id: 'challenge_001',
    title: 'Daily Challenge',
    description:
        "Today's challenge: Complete your top 3 tasks to start the day strong!",
  );

  // ── Today's tasks ─────────────────────────────────────────────────────────
  static final List<TaskModel> todayTasks = [
    TaskModel(
      id: 'task_002',
      title: 'Wireframe for E commerce',
      category: 'Design',
      date: DateTime.now(),
      duration: '2 Hours',
      breakDuration: '10 min break',
      progressPercent: 0.0,
      startTime: '10:00AM',
      endTime: '12:00AM',
      status: TaskStatus.pending,
    ),
    TaskModel(
      id: 'task_003',
      title: 'High Fidelity for checkout feature',
      category: 'Design',
      date: DateTime.now(),
      duration: '2 Hours',
      breakDuration: '10 min break',
      progressPercent: 1.0,
      startTime: '10:00AM',
      endTime: '12:00PM',
      status: TaskStatus.completed,
    ),
    TaskModel(
      id: 'task_004',
      title: 'User research for onboarding flow',
      category: 'Research',
      date: DateTime.now(),
      duration: '1.5 Hours',
      breakDuration: '5 min break',
      progressPercent: 0.4,
      startTime: '01:00PM',
      endTime: '02:30PM',
      status: TaskStatus.inProgress,
    ),
  ];
}

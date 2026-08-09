class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://10.0.2.2:3000'; // local
  // static const String baseUrl = 'http://localhost:3000';
  // static const String baseUrl = 'https://ai-video-backend-skcn.onrender.com'; // prod
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String users = '/user';
  static const String uploadImage = '/upload/image';
  static const String generateVideo = '/video/generate';
  static const String generateCaption = '/caption/generate-caption';

  static const String goals = '/goals';
  static const String tasks = '/tasks';
  static String tasksByGoal(int goalId) => '/tasks/goal/$goalId';
  static const String taskStatuses = '/master/taskStatuses';
  static const String priorities = '/master/priorities';

  static String goalById(int id) => '/goals/$id';
  static String goalToggle(int id) => '/goals/$id/toggle';
  static String taskById(int id) => '/tasks/$id';
  static String taskToggle(int id) => '/tasks/$id/toggle';

  static const String subtasks = '/subtasks';
  static String subtaskById(int id) => '/subtasks/$id';
  static String subtasksByTask(int taskId) => '/subtasks/task/$taskId';
}

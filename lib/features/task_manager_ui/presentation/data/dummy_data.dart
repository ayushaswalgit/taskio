class DummyData {
  DummyData._();

  static const categories = ['All', 'Workspace', 'Portfolio', 'Personal', 'Focus'];

  static const overviewCards = [
    _Overview(title: 'Total Projects', value: '16', note: 'Increased 8 project from\nlast month'),
    _Overview(title: 'Ended Projects', value: '8', note: 'Increased 4 project from\nlast month'),
    _Overview(title: 'Running Projects', value: '4', note: 'Down 2 projects from\nlast month'),
    _Overview(title: 'Pending Projects', value: '2', note: 'Down 2 projects from\nlast month'),
  ];

  static const taskToday = [
    _TodayTask(
      title: 'High Fidelity for Landing Page',
      date: '11 Apr, 2025',
      time: '10:00 AM - 12:00 PM',
      done: false,
    ),
    _TodayTask(
      title: 'Wireframe Design for Landing Page',
      date: '11 Apr, 2025',
      time: '01:00 PM - 02:30 PM',
      done: true,
    ),
  ];
}

class _Overview {
  const _Overview({
    required this.title,
    required this.value,
    required this.note,
  });

  final String title;
  final String value;
  final String note;
}

class _TodayTask {
  const _TodayTask({
    required this.title,
    required this.date,
    required this.time,
    required this.done,
  });

  final String title;
  final String date;
  final String time;
  final bool done;
}


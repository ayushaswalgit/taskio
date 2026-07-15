class NotificationModel {
  final int id;
  final String title;
  final String body;
  final String? payload;
  final DateTime? scheduledDate;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    this.payload,
    this.scheduledDate,
  });
}
/// Model for the Daily Challenge banner shown on the home screen.
class ChallengeModel {
  final String id;
  final String title;
  final String description;
  final bool isDismissed;
  final bool isDone;

  const ChallengeModel({
    required this.id,
    required this.title,
    required this.description,
    this.isDismissed = false,
    this.isDone = false,
  });
}

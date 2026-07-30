/// Model representing the logged-in user shown in the home header.
class UserModel {
  final String name;
  final String avatarPath; // local asset or network URL
  final bool hasNotification;

  const UserModel({
    required this.name,
    required this.avatarPath,
    this.hasNotification = false,
  });
}

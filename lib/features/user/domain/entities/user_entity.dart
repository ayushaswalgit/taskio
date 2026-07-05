import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.profileImageUrl = '',
    this.role = '',
  });

  final String id;
  final String name;
  final String email;
  final String profileImageUrl;
  final String role;


  String get displayFirstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'there';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  bool get hasProfileImage => profileImageUrl.trim().isNotEmpty;

  @override
  List<Object?> get props => [id, name, email, profileImageUrl, role];
}

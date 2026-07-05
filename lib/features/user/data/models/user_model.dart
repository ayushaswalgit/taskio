import 'package:hive/hive.dart';

import '../../domain/entities/user_entity.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImageUrl = '',
    this.role = '',
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String email;

  @HiveField(3)
  final String profileImageUrl;

  @HiveField(4)
  final String role;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      profileImageUrl: (json['profileImage'] ??
              json['profile_image'] ??
              json['avatar'] ??
              json['imageUrl'] ??
              '')
          .toString(),
      role: (json['role'] ?? '').toString(),
    );
  }

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      name: name,
      email: email,
      profileImageUrl: profileImageUrl,
      role: role,
    );
  }
}

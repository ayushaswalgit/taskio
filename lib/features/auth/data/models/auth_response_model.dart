import '../../../user/data/models/user_model.dart';
import '../../domain/entities/auth_session.dart';

class AuthResponseModel {
  AuthResponseModel({required this.token, required this.user});

  final String token;
  final UserModel user;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final value = json['token'] ?? json['access_token'] ?? json['jwt'];
    if (value is! String || value.isEmpty) {
      throw Exception('Token missing in response.');
    }

    final userJson = json['user'];
    final UserModel user;
    if (userJson is Map<String, dynamic>) {
      user = UserModel.fromJson(userJson);
    } else {
      user = UserModel(
        id: (json['_id'] ?? json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
        profileImageUrl: (json['profileImage'] ?? json['avatar'] ?? '').toString(),
        role: (json['role'] ?? '').toString(),
      );
    }

    return AuthResponseModel(token: value, user: user);
  }

  AuthSession toEntity() => AuthSession(token: token);
}

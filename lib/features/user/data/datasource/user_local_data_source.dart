import 'package:hive/hive.dart';

import '../models/user_model.dart';


class UserLocalDataSource {
  UserLocalDataSource({Box<UserModel>? userBox})
      : _userBox = userBox ?? Hive.box<UserModel>('userBox');

  final Box<UserModel> _userBox;
  static const String currentUserKey = 'currentUser';

  Future<void> saveUser(UserModel user) async {
    await _userBox.put(currentUserKey, user);
  }

  UserModel? getUser() => _userBox.get(currentUserKey);

  Future<void> clearUser() async {
    await _userBox.delete(currentUserKey);
  }
}

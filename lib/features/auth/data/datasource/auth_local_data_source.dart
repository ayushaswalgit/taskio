import '../../../../core/storage/secure_storage_service.dart';


class AuthLocalDataSource {
  AuthLocalDataSource({required SecureStorageService storage}) : _storage = storage;

  final SecureStorageService _storage;

  Future<void> saveToken(String token) => _storage.saveToken(token);

  Future<String?> getToken() => _storage.getToken();

  Future<void> clearToken() => _storage.deleteToken();
}

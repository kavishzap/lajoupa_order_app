import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the last signed-in user on this device for MPIN-only re-entry.
class LocalUserService {
  LocalUserService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const _userIdKey = 'local_user_id';
  static const _emailKey = 'local_user_email';

  Future<void> saveUser({
    required String userId,
    required String email,
  }) async {
    await Future.wait([
      _storage.write(key: _userIdKey, value: userId),
      _storage.write(key: _emailKey, value: email.trim().toLowerCase()),
    ]);
  }

  Future<String?> getSavedUserId() => _storage.read(key: _userIdKey);

  Future<String?> getSavedEmail() => _storage.read(key: _emailKey);

  Future<bool> hasSavedUser() async {
    final userId = await getSavedUserId();
    return userId != null && userId.isNotEmpty;
  }

  Future<void> clearUser() async {
    await Future.wait([
      _storage.delete(key: _userIdKey),
      _storage.delete(key: _emailKey),
    ]);
  }

  /// Keeps email for login prefill but removes remembered user id.
  Future<void> clearRememberedUser() async {
    await _storage.delete(key: _userIdKey);
  }
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class MpinService {
  MpinService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const _mpinPrefix = 'mpin_';
  static const _pendingMpinKey = 'pending_mpin_setup';

  String _mpinKey(String userId) => '$_mpinPrefix$userId';

  Future<bool> hasMpin(String userId) async {
    final value = await _storage.read(key: _mpinKey(userId));
    return value != null && value.length == 4;
  }

  Future<void> saveMpin(String userId, String mpin) async {
    await _storage.write(key: _mpinKey(userId), value: mpin);
  }

  Future<bool> verifyMpin(String userId, String mpin) async {
    final stored = await _storage.read(key: _mpinKey(userId));
    return stored == mpin;
  }

  Future<void> clearMpin(String userId) async {
    await _storage.delete(key: _mpinKey(userId));
  }

  Future<void> setPendingMpin(String mpin) async {
    await _storage.write(key: _pendingMpinKey, value: mpin);
  }

  Future<String?> getPendingMpin() async {
    return _storage.read(key: _pendingMpinKey);
  }

  Future<void> clearPendingMpin() async {
    await _storage.delete(key: _pendingMpinKey);
  }
}

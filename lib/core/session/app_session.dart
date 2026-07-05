import 'package:flutter/foundation.dart';

/// Tracks whether the user has unlocked the app with MPIN this session.
class AppSession extends ChangeNotifier {
  bool _isMpinUnlocked = false;

  bool get isMpinUnlocked => _isMpinUnlocked;

  void unlock() {
    if (_isMpinUnlocked) return;
    _isMpinUnlocked = true;
    notifyListeners();
  }

  void lock() {
    if (!_isMpinUnlocked) return;
    _isMpinUnlocked = false;
    notifyListeners();
  }
}

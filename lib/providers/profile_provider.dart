import 'package:flutter/foundation.dart';

/// Owns editable profile details and local preference state.
class ProfileProvider extends ChangeNotifier {
  String _displayName = 'Livia Vaccaro';
  bool _notificationsEnabled = true;

  String get displayName => _displayName;
  bool get notificationsEnabled => _notificationsEnabled;

  void updateDisplayName(String value) {
    final cleaned = value.trim();
    if (cleaned.isEmpty || cleaned == _displayName) return;
    _displayName = cleaned;
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    if (_notificationsEnabled == value) return;
    _notificationsEnabled = value;
    notifyListeners();
  }
}

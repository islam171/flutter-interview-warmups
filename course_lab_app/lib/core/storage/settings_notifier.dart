import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._prefs);

  final SharedPreferences _prefs;

  static const _darkModeKey = 'dark_mode';
  static const _defaultLevelKey = 'default_level';
  static const _photoPathKey = 'profile_photo_path';

  bool get isDarkMode => _prefs.getBool(_darkModeKey) ?? false;
  String get defaultLevel => _prefs.getString(_defaultLevelKey) ?? 'All';
  String? get profilePhotoPath => _prefs.getString(_photoPathKey);

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(_darkModeKey, value);
    notifyListeners();
  }

  Future<void> setDefaultLevel(String level) async {
    await _prefs.setString(_defaultLevelKey, level);
    notifyListeners();
  }

  Future<void> setProfilePhotoPath(String? path) async {
    if (path == null) {
      await _prefs.remove(_photoPathKey);
    } else {
      await _prefs.setString(_photoPathKey, path);
    }
    notifyListeners();
  }
}

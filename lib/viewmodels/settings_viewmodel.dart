import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/constants.dart';

class SettingsViewModel extends ChangeNotifier {
  final SharedPreferences _prefs;

  String _languageCode;
  ThemeMode _themeMode;
  String _apiKey;

  SettingsViewModel(
    this._prefs,
    this._languageCode,
    this._themeMode,
    this._apiKey,
  );

  String get languageCode => _languageCode;
  ThemeMode get themeMode => _themeMode;
  String get apiKey {
    if (_apiKey.trim().isNotEmpty) return _apiKey;
    return dotenv.env['XAI_API_KEY'] ?? '';
  }

  bool get hasApiKey => apiKey.trim().isNotEmpty;

  Future<void> setLanguage(String code) async {
    if (_languageCode == code) return;
    _languageCode = code;
    await _prefs.setString(AppConstants.languageCodePref, code);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _prefs.setString(AppConstants.themeModeKey, _themeModeToString(mode));
    notifyListeners();
  }

  Future<void> saveApiKey(String key) async {
    _apiKey = key.trim();
    await _prefs.setString(AppConstants.apiKeyPref, _apiKey);
    notifyListeners();
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}

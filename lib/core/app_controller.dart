import "package:flutter/material.dart";
import "package:shared_preferences/shared_preferences.dart";

import "strings.dart";

class AppController extends ChangeNotifier {
  AppController(this._prefs) {
    _localeCode = _prefs.getString(_localeKey) ?? "en";
    _baseUrl = _prefs.getString(_baseUrlKey) ?? defaultBaseUrl;
  }

  static const String _localeKey = "app.locale";
  static const String _baseUrlKey = "app.base_url";
  static const String defaultBaseUrl = String.fromEnvironment(
    "ETHBAT_API_BASE",
    defaultValue: "https://ethbat-backend.onrender.com/",
  );

  final SharedPreferences _prefs;

  late String _localeCode;
  late String _baseUrl;
  bool _challengeActionsBlocked = false;

  Locale get locale => Locale(_localeCode);
  bool get isArabic => _localeCode == "ar";
  Strings get strings => Strings(isArabic: isArabic);
  String get baseUrl => _baseUrl;
  bool get challengeActionsBlocked => _challengeActionsBlocked;

  Future<void> setLocaleCode(String value) async {
    if (value == _localeCode) {
      return;
    }
    _localeCode = value;
    await _prefs.setString(_localeKey, value);
    notifyListeners();
  }

  Future<void> setBaseUrl(String value) async {
    final trimmed = value.trim();
    final normalized = trimmed.isEmpty
        ? defaultBaseUrl
        : (trimmed.endsWith("/") ? trimmed : "$trimmed/");
    if (normalized == _baseUrl) {
      return;
    }
    _baseUrl = normalized;
    await _prefs.setString(_baseUrlKey, normalized);
    notifyListeners();
  }

  void setChallengeActionsBlocked(bool value) {
    if (_challengeActionsBlocked == value) {
      return;
    }
    _challengeActionsBlocked = value;
    notifyListeners();
  }
}

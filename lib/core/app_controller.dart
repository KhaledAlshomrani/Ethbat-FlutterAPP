// Import Flutter material package for ChangeNotifier and Locale
import "package:flutter/material.dart";

// Import SharedPreferences package to store data locally on the device
import "package:shared_preferences/shared_preferences.dart";

// Import custom Strings class for localization/text handling
import "strings.dart";

// AppController manages app-wide settings and state
class AppController extends ChangeNotifier {

  // Constructor
  // Receives SharedPreferences instance and loads saved values
  AppController(this._prefs) {

    // Load saved locale code from local storage
    // If nothing is saved, default to English ("en")
    _localeCode = _prefs.getString(_localeKey) ?? "en";

    // Load saved API base URL
    // If nothing is saved, use the defaultBaseUrl
    _baseUrl = _prefs.getString(_baseUrlKey) ?? defaultBaseUrl;
  }

  // Key used to save locale in SharedPreferences
  static const String _localeKey = "app.locale";

  // Key used to save API base URL in SharedPreferences
  static const String _baseUrlKey = "app.base_url";

  // Default backend API URL
  // Can be overridden using environment variable ETHBAT_API_BASE
  static const String defaultBaseUrl = String.fromEnvironment(
    "ETHBAT_API_BASE",
    defaultValue: "https://ethbat-backend.onrender.com/",
  );

  // SharedPreferences object used for local storage
  final SharedPreferences _prefs;

  // Stores current language code
  late String _localeCode;

  // Stores current API base URL
  late String _baseUrl;

  // Controls whether challenge actions are blocked or not
  bool _challengeActionsBlocked = false;

  // Returns current locale object
  Locale get locale => Locale(_localeCode);

  // Returns true if current language is Arabic
  bool get isArabic => _localeCode == "ar";

  // Returns Strings object based on current language
  Strings get strings => Strings(isArabic: isArabic);

  // Returns current backend API URL
  String get baseUrl => _baseUrl;

  // Returns whether challenge actions are blocked
  bool get challengeActionsBlocked => _challengeActionsBlocked;

  // Changes app language
  Future<void> setLocaleCode(String value) async {

    // If selected language is already active, do nothing
    if (value == _localeCode) {
      return;
    }

    // Update current locale code
    _localeCode = value;

    // Save new locale locally
    await _prefs.setString(_localeKey, value);

    // Notify UI widgets to rebuild with new language
    notifyListeners();
  }

  // Changes backend API base URL
  Future<void> setBaseUrl(String value) async {

    // Remove spaces from beginning/end
    final trimmed = value.trim();

    // Normalize URL
    // If empty -> use default URL
    // If URL does not end with "/" -> add it
    final normalized = trimmed.isEmpty
        ? defaultBaseUrl
        : (trimmed.endsWith("/") ? trimmed : "$trimmed/");

    // If URL did not change, do nothing
    if (normalized == _baseUrl) {
      return;
    }

    // Update base URL
    _baseUrl = normalized;

    // Save new URL locally
    await _prefs.setString(_baseUrlKey, normalized);

    // Notify UI to rebuild
    notifyListeners();
  }

  // Enables or disables challenge actions
  void setChallengeActionsBlocked(bool value) {

    // If value is already the same, do nothing
    if (_challengeActionsBlocked == value) {
      return;
    }

    // Update block status
    _challengeActionsBlocked = value;

    // Notify UI widgets about the change
    notifyListeners();
  }
}

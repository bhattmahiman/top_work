import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  bool _isDarkMode;
  bool _loggedIn;
  String _studentName;

  final SharedPreferences preferences;

  AppSettings({
    required bool isDarkMode,
    required bool loggedIn,
    required String studentName,
    required this.preferences,
  }) : _isDarkMode = isDarkMode,
       _loggedIn = loggedIn,
       _studentName = studentName;

  bool get isDarkMode => _isDarkMode;
  bool get loggedIn => _loggedIn;
  String get studentName => _studentName;

  // Toggle dark mode
  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();

    await preferences.setBool('dark_mode', value);
  }

  // Toggle login status
  Future<void> toggleLogin() async {
    _loggedIn = !_loggedIn;
    notifyListeners();

    await preferences.setBool('logged_in', _loggedIn);
  }

  // Save student name
  Future<bool> saveStudentName(String name) async {
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) {
      return false;
    }

    await preferences.setString('student_name', trimmedName);

    _studentName = trimmedName;
    notifyListeners();

    return true;
  }

  // Reset all preferences
  Future<void> resetPreferences() async {
    await preferences.remove('dark_mode');
    await preferences.remove('logged_in');
    await preferences.remove('student_name');

    _isDarkMode = false;
    _loggedIn = false;
    _studentName = '';

    notifyListeners();
  }
}

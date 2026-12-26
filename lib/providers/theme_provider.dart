import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Saves light/dark mode choice on the phone so it stays after closing the app.
class ThemeProvider extends ChangeNotifier {
  static const String _prefKey = 'is_dark_mode';

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  // Load saved theme when the app opens.
  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDark = prefs.getBool(_prefKey) ?? false;
    _themeMode = savedDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // Toggle theme and save it to device storage.
  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, isDarkMode);
  }
}

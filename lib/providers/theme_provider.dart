// lib/providers/theme_provider.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  // FIX: This method is now public, so it can be called from the
  // initialization screen to ensure the theme is loaded before the UI builds.
  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    notifyListeners();
  }

  void toggleTheme(bool isOn) async {
    _isDarkMode = isOn;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isOn);
    notifyListeners();
  }

  // Your theme data getters are great, let's keep them here.
  ThemeData get lightTheme => ThemeData.light(useMaterial3: true).copyWith(
    scaffoldBackgroundColor: const Color(0xFFF0F4F0),
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
  );

  ThemeData get darkTheme => ThemeData.dark(useMaterial3: true).copyWith(
    scaffoldBackgroundColor: const Color(0xFF121212),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4CAF50),
      brightness: Brightness.dark,
    ),
  );
}
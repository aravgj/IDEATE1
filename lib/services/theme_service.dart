import 'package:flutter/material.dart';

class ThemeService extends ChangeNotifier {
  // Singleton pattern
  static final ThemeService _instance = ThemeService._internal();
  factory ThemeService() => _instance;
  ThemeService._internal();

  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  // Dark theme colors
  static const darkBackground = Color(0xFF1a1a2e);
  static const darkSurface = Color(0xFF16213e);
  static const darkPrimary = Color(0xFF4a148c);
  static const darkSecondary = Color(0xFF7c4dff);

  // Light theme colors
  static const lightBackground = Color(0xFFF5F5F7);
  static const lightSurface = Colors.white;
  static const lightPrimary = Color(0xFF6200EE);
  static const lightSecondary = Color(0xFF03DAC6);

  // Get current theme colors
  Color get backgroundColor => _isDarkMode ? darkBackground : lightBackground;
  Color get surfaceColor => _isDarkMode ? darkSurface : lightSurface;
  Color get primaryColor => _isDarkMode ? darkPrimary : lightPrimary;
  Color get textColor => _isDarkMode ? Colors.white : Colors.black87;
  Color get subtitleColor => _isDarkMode ? Colors.white70 : Colors.black54;
  Color get cardColor => _isDarkMode 
      ? Colors.white.withOpacity(0.1) 
      : Colors.white;
  Color get borderColor => _isDarkMode 
      ? Colors.white.withOpacity(0.2) 
      : Colors.grey.withOpacity(0.2);

  // Gradient colors
  List<Color> get gradientColors => _isDarkMode
      ? [
          const Color(0xFF0d47a1),
          const Color(0xFF4a148c),
          const Color(0xFF1a237e),
        ]
      : [
          const Color(0xFF667eea),
          const Color(0xFF764ba2),
          const Color(0xFFf093fb),
        ];
}
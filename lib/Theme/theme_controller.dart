import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  int _selectedColorIndex = 5;

  // 🔥 7 Professional Colors
  final List<Color> primaryColors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.purple,
    Colors.amber,
    Colors.teal,
    Colors.pink,
  ];

  ThemeMode get themeMode => _themeMode;

  Color get primaryColor => primaryColors[_selectedColorIndex];

  int get selectedColorIndex => _selectedColorIndex;

  ThemeController() {
    _loadSettings();
  }

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    _saveSettings();
    notifyListeners();
  }

  void changePrimaryColor(int index) {
    _selectedColorIndex = index;
    _saveSettings();
    notifyListeners();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    bool isDark = prefs.getBool('isDark') ?? false;
    int savedIndex = prefs.getInt('colorIndex') ?? 0;

    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    _selectedColorIndex = savedIndex;

    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isDark', _themeMode == ThemeMode.dark);
    await prefs.setInt('colorIndex', _selectedColorIndex);
  }
}

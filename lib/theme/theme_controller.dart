import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  static const String _modeKey = 'theme_mode';
  static const String _accentKey = 'accent_index';
  static const String _animKey = 'animations_enabled';

  static const List<Color> accentColors = [
    Color(0xFF4F46E5),
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFFCA8A04),
    Color(0xFFEA580C),
    Color(0xFFDC2626),
  ];

  static const List<String> accentNames = [
    'Purple',
    'Blue',
    'Green',
    'Yellow',
    'Orange',
    'Red',
  ];

  ThemeMode _mode = ThemeMode.system;
  int _accentIndex = 0;
  bool _animationsEnabled = true;

  ThemeMode get mode => _mode;
  int get accentIndex => _accentIndex;
  Color get accentColor => accentColors[_accentIndex];
  bool get animationsEnabled => _animationsEnabled;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _mode = _parseMode(prefs.getString(_modeKey));
    _accentIndex = prefs.getInt(_accentKey) ?? 0;
    _animationsEnabled = prefs.getBool(_animKey) ?? true;
    if (_accentIndex < 0 || _accentIndex >= accentColors.length) {
      _accentIndex = 0;
    }
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, _serializeMode(mode));
  }

  Future<void> setAccent(int index) async {
    if (index < 0 || index >= accentColors.length) return;
    _accentIndex = index;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_accentKey, index);
  }

  Future<void> setAnimations(bool value) async {
    _animationsEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_animKey, value);
  }

  static ThemeMode _parseMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _serializeMode(ThemeMode mode) {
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

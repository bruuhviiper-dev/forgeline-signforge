import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  ThemeMode _themeMode     = ThemeMode.system;
  bool      _onboardingDone = false;

  static const _keyTheme = 'theme_mode';
  static const _keyOnb   = 'onboarding_done';

  ThemeMode get themeMode      => _themeMode;
  bool      get onboardingDone => _onboardingDone;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getInt(_keyTheme) ?? 0;
    _themeMode      = ThemeMode.values[raw.clamp(0, 2)];
    _onboardingDone = prefs.getBool(_keyOnb) ?? false;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTheme, mode.index);
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnb, true);
  }
}

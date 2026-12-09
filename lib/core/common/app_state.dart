import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  ThemeMode _themeMode      = ThemeMode.system;
  bool      _onboardingDone = false;
  bool      _notifsEnabled  = false;

  // Free tier: 3 signings per day
  static const freeDailyLimit = 3;
  int  _signingsToday = 0;
  int  _signingsDay   = 0; // day-of-year when counter was last reset

  static const _keyTheme      = 'theme_mode';
  static const _keyOnb        = 'onboarding_done';
  static const _keyNotifs     = 'notifs_enabled';
  static const _keyCount      = 'signings_today';
  static const _keyDay        = 'signings_day';

  ThemeMode get themeMode      => _themeMode;
  bool      get onboardingDone => _onboardingDone;
  bool      get notifsEnabled  => _notifsEnabled;
  int       get signingsToday  => _signingsToday;
  bool      get freeLimitReached => _signingsToday >= freeDailyLimit;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getInt(_keyTheme) ?? 0;
    _themeMode      = ThemeMode.values[raw.clamp(0, 2)];
    _onboardingDone = prefs.getBool(_keyOnb)   ?? false;
    _notifsEnabled  = prefs.getBool(_keyNotifs) ?? false;
    _signingsToday  = prefs.getInt(_keyCount)   ?? 0;
    _signingsDay    = prefs.getInt(_keyDay)      ?? 0;

    // Reset counter if it's a new day
    final today = _dayOfYear();
    if (today != _signingsDay) {
      _signingsToday = 0;
      _signingsDay   = today;
      await prefs.setInt(_keyCount, 0);
      await prefs.setInt(_keyDay,   today);
    }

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

  Future<void> setNotifsEnabled(bool enabled) async {
    _notifsEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotifs, enabled);
  }

  /// Records a free signing. Pro users bypass this entirely.
  Future<void> recordSigning() async {
    final today = _dayOfYear();
    if (today != _signingsDay) {
      _signingsToday = 0;
      _signingsDay   = today;
    }
    _signingsToday++;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCount, _signingsToday);
    await prefs.setInt(_keyDay,   _signingsDay);
  }

  static int _dayOfYear() {
    final now    = DateTime.now();
    final start  = DateTime(now.year, 1, 1);
    return now.difference(start).inDays;
  }
}

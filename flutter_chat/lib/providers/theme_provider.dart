import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'auth_provider.dart';

class ThemeProvider with ChangeNotifier {
  final ApiService apiService;
  ThemeMode _themeMode = ThemeMode.system;
  bool _isSaving = false;
  String? _lastLoadedPreference;

  ThemeProvider({required this.apiService});

  ThemeMode get themeMode => _themeMode;
  bool get isSaving => _isSaving;

  Future<void> initializeFromUser(Map<String, dynamic>? user) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('theme_preference');
    final source = user?['themePreference']?.toString() ?? saved ?? 'system';
    if (_lastLoadedPreference == source) return;
    _lastLoadedPreference = source;
    _themeMode = _fromString(source);
    notifyListeners();
  }

  Future<void> setThemePreference(
    ThemeMode mode, {
    AuthProvider? authProvider,
  }) async {
    _themeMode = mode;
    notifyListeners();

    final pref = _toString(mode);
    _lastLoadedPreference = pref;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_preference', pref);

    if (authProvider?.isAuthenticated == true) {
      _isSaving = true;
      notifyListeners();
      try {
        final res = await apiService.updateThemePreference(pref);
        authProvider?.updateLocalUser(res.data);
      } catch (_) {
        // Keep local preference even if backend sync fails.
      } finally {
        _isSaving = false;
        notifyListeners();
      }
    }
  }

  ThemeMode _fromString(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _toString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      default:
        return 'system';
    }
  }
}

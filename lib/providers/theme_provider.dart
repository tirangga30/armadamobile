import 'package:flutter/material.dart';
import '../core/storage/secure_storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final SecureStorageService _storageService;
  ThemeMode _themeMode = ThemeMode.light;

  ThemeProvider({required SecureStorageService storageService})
      : _storageService = storageService {
    _loadTheme();
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> _loadTheme() async {
    final saved = await _storageService.getThemeMode();
    if (saved == 'dark') {
      _themeMode = ThemeMode.dark;
      notifyListeners();
    } else if (saved == 'light') {
      _themeMode = ThemeMode.light;
      notifyListeners();
    }
  }

  Future<void> toggleTheme() async {
    if (_themeMode == ThemeMode.dark) {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.dark;
    }
    notifyListeners();
    await _storageService.saveThemeMode(_themeMode == ThemeMode.dark ? 'dark' : 'light');
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storageService.saveThemeMode(mode == ThemeMode.dark ? 'dark' : 'light');
  }
}

// lib/controllers/theme_controller.dart
import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class ThemeController extends ChangeNotifier {
  bool isDark = false;

  Future<void> init() async {
    isDark = await StorageService.getDarkMode();
    notifyListeners();
  }

  Future<void> toggle() async {
    isDark = !isDark;
    await StorageService.setDarkMode(isDark);
    notifyListeners();
  }
}



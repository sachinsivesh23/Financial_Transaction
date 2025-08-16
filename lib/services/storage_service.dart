// lib/services/storage_service.dart
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _kTxKey = 'tx_state';
  static const _kThemeKey = 'dark_mode';
  static const _kSortFieldKey = 'tx_sort_field';
  static const _kSortAscKey = 'tx_sort_asc';
  static const _kUserNameKey = 'user_name';

  // Transactions
  static Future<String?> loadSavedTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kTxKey);
  }

  static Future<void> saveTransactions(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTxKey, json);
  }

  // Asset (initial)
  static Future<String> loadAssetTransactions() async {
    return rootBundle.loadString('assets/transactions.json');
  }

  // Theme
  static Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kThemeKey) ?? false;
  }

  static Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kThemeKey, value);
  }

  // Sort persistence
  static Future<String> getSortField() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kSortFieldKey) ?? 'date';
  }

  static Future<bool> getSortAsc() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kSortAscKey) ?? false;
  }

  static Future<void> setSort(String field, bool asc) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSortFieldKey, field);
    await prefs.setBool(_kSortAscKey, asc);
  }

  // Username
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserNameKey);
  }

  static Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserNameKey, name);
  }
}
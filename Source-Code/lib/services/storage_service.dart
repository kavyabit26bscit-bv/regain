import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/recovery_case.dart';

class StorageService {
  StorageService([this._preferences]);

  SharedPreferences? _preferences;

  Future<SharedPreferences> _prefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<List<RecoveryCase>> loadCases() async {
    try {
      final prefs = await _prefs();
      final raw = prefs.getString(AppConstants.storageCasesKey);
      if (raw == null || raw.isEmpty) {
        return <RecoveryCase>[];
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return <RecoveryCase>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RecoveryCase.fromJson)
          .toList();
    } catch (_) {
      return <RecoveryCase>[];
    }
  }

  Future<void> saveCases(List<RecoveryCase> cases) async {
    final prefs = await _prefs();
    final encoded = jsonEncode(cases.map((item) => item.toJson()).toList());
    await prefs.setString(AppConstants.storageCasesKey, encoded);
  }

  Future<bool> isSeeded() async {
    final prefs = await _prefs();
    return prefs.getBool(AppConstants.storageSeededKey) ?? false;
  }

  Future<void> markSeeded() async {
    final prefs = await _prefs();
    await prefs.setBool(AppConstants.storageSeededKey, true);
  }

  Future<bool> hasCompletedOnboarding() async {
    final prefs = await _prefs();
    return prefs.getBool(AppConstants.storageOnboardingKey) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await _prefs();
    await prefs.setBool(AppConstants.storageOnboardingKey, completed);
  }

  Future<Set<String>> loadCompletedSecurityTips() async {
    final prefs = await _prefs();
    final list = prefs.getStringList(AppConstants.storageSecurityTipsKey);
    return list?.toSet() ?? <String>{};
  }

  Future<void> saveCompletedSecurityTips(Set<String> tipIds) async {
    final prefs = await _prefs();
    await prefs.setStringList(
      AppConstants.storageSecurityTipsKey,
      tipIds.toList(),
    );
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await _prefs();
    final raw = prefs.getString(AppConstants.storageThemeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await _prefs();
    await prefs.setString(AppConstants.storageThemeModeKey, mode.name);
  }

  Future<void> clearAllData() async {
    final prefs = await _prefs();
    await prefs.remove(AppConstants.storageCasesKey);
    await prefs.setBool(AppConstants.storageSeededKey, true);
  }
}

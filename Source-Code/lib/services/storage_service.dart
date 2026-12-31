import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/recovery_case.dart';
import '../models/wizard_draft.dart';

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

  Future<WizardDraft?> loadWizardDraft() async {
    try {
      final prefs = await _prefs();
      final raw = prefs.getString(AppConstants.storageWizardDraftKey);
      if (raw == null || raw.isEmpty) {
        return null;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      return WizardDraft.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveWizardDraft(WizardDraft draft) async {
    final prefs = await _prefs();
    await prefs.setString(
      AppConstants.storageWizardDraftKey,
      jsonEncode(draft.toJson()),
    );
  }

  Future<void> clearWizardDraft() async {
    final prefs = await _prefs();
    await prefs.remove(AppConstants.storageWizardDraftKey);
  }

  Future<DateTime?> loadLastSavedAt() async {
    final prefs = await _prefs();
    final raw = prefs.getString(AppConstants.storageLastSavedKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return DateTime.tryParse(raw);
  }

  Future<void> saveLastSavedAt(DateTime timestamp) async {
    final prefs = await _prefs();
    await prefs.setString(
      AppConstants.storageLastSavedKey,
      timestamp.toIso8601String(),
    );
  }

  Future<bool> loadNotificationsEnabled() async {
    final prefs = await _prefs();
    return prefs.getBool(AppConstants.storageNotificationsEnabledKey) ?? true;
  }

  Future<void> saveNotificationsEnabled(bool enabled) async {
    final prefs = await _prefs();
    await prefs.setBool(AppConstants.storageNotificationsEnabledKey, enabled);
  }

  Future<Set<String>> loadReadNotificationIds() async {
    final prefs = await _prefs();
    return prefs.getStringList(AppConstants.storageReadNotifIdsKey)?.toSet() ??
        <String>{};
  }

  Future<void> saveReadNotificationIds(Set<String> ids) async {
    final prefs = await _prefs();
    await prefs.setStringList(AppConstants.storageReadNotifIdsKey, ids.toList());
  }

  Future<Set<String>> loadDismissedNotificationIds() async {
    final prefs = await _prefs();
    return prefs
            .getStringList(AppConstants.storageDismissedNotifIdsKey)
            ?.toSet() ??
        <String>{};
  }

  Future<void> saveDismissedNotificationIds(Set<String> ids) async {
    final prefs = await _prefs();
    await prefs.setStringList(
      AppConstants.storageDismissedNotifIdsKey,
      ids.toList(),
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

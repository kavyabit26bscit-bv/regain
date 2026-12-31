import 'package:material_ui/material_ui.dart';

import '../data/platform_catalog.dart';
import '../data/recovery_templates.dart';
import '../models/app_notification.dart';
import '../models/lock_reason.dart';
import '../models/platform_template.dart';
import '../models/recovery_case.dart';
import '../models/recovery_note.dart';
import '../models/user_account.dart';
import '../models/wizard_draft.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../utils/id_generator.dart';

class RegainIdController extends ChangeNotifier {
  RegainIdController({
    StorageService? storageService,
    AuthService? authService,
  })  : _storage = storageService ?? StorageService(),
        _auth = authService ?? AuthService();

  final StorageService _storage;
  final AuthService _auth;

  final List<RecoveryCase> _cases = <RecoveryCase>[];
  final Set<String> _completedSecurityTips = <String>{};
  final Set<String> _readNotificationIds = <String>{};
  final Set<String> _dismissedNotificationIds = <String>{};
  bool _notificationsEnabled = true;
  ThemeMode _themeMode = ThemeMode.system;
  bool _hasCompletedOnboarding = false;
  UserAccount? _currentUser;
  bool _isGuestMode = false;
  WizardDraft? _wizardDraft;
  DateTime? _lastSavedAt;
  bool _isLoaded = false;

  List<RecoveryCase> get cases => List<RecoveryCase>.unmodifiable(_cases);

  ThemeMode get themeMode => _themeMode;

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;

  UserAccount? get currentUser => _currentUser;

  bool get isGuestMode => _isGuestMode;

  bool get isAuthenticated => _currentUser != null || _isGuestMode;

  WizardDraft? get wizardDraft => _wizardDraft;

  DateTime? get lastSavedAt => _lastSavedAt;

  bool get notificationsEnabled => _notificationsEnabled;

  List<AppNotification> get pendingNotifications {
    if (!_notificationsEnabled) {
      return const <AppNotification>[];
    }
    final items = <AppNotification>[];

    for (final c in _cases) {
      if (c.status == CaseStatus.recovered) {
        continue;
      }
      final pending = c.steps.where((step) => !step.isCompleted).toList();
      if (c.status == CaseStatus.waiting) {
        final id = 'notif_wait_${c.id}';
        if (!_dismissedNotificationIds.contains(id)) {
          items.add(
            AppNotification(
              id: id,
              title: 'Check ticket reply: ${c.platformName}',
              body:
                  'Your ${c.accountLabel} case is waiting review (typical wait: ${c.typicalWaitTime}).',
              severity: NotificationSeverity.warning,
              target: NotificationTarget.caseDetail,
              timestamp: c.updatedAt,
              caseId: c.id,
              isRead: _readNotificationIds.contains(id),
            ),
          );
        }
      } else if (pending.isNotEmpty) {
        final nextCritical = pending.where((s) => s.isCritical).toList();
        final nextStep =
            nextCritical.isNotEmpty ? nextCritical.first : pending.first;
        final isUrgent = c.urgency == CaseUrgency.critical ||
            c.urgency == CaseUrgency.high;
        final id = 'notif_step_${c.id}_${nextStep.id}';
        if (!_dismissedNotificationIds.contains(id)) {
          items.add(
            AppNotification(
              id: id,
              title: isUrgent
                  ? 'Pending task (${c.urgency.label}): ${c.platformName}'
                  : 'Next step: ${c.platformName}',
              body:
                  '${nextStep.title} (${pending.length} pending task${pending.length == 1 ? '' : 's'} left).',
              severity: c.urgency == CaseUrgency.critical
                  ? NotificationSeverity.critical
                  : (isUrgent
                      ? NotificationSeverity.warning
                      : NotificationSeverity.info),
              target: NotificationTarget.caseDetail,
              timestamp: c.updatedAt,
              caseId: c.id,
              isRead: _readNotificationIds.contains(id),
            ),
          );
        }
      }
    }

    if (_wizardDraft != null) {
      final id = 'notif_draft_${_wizardDraft!.platformId}';
      if (!_dismissedNotificationIds.contains(id)) {
        final platform = PlatformCatalog.byId(_wizardDraft!.platformId);
        items.add(
          AppNotification(
            id: id,
            title: 'Unfinished recovery draft',
            body:
                'Continue your saved ${platform.name} wizard from step ${_wizardDraft!.stepIndex + 1} of 4.',
            severity: NotificationSeverity.info,
            target: NotificationTarget.wizard,
            timestamp: _wizardDraft!.updatedAt,
            isRead: _readNotificationIds.contains(id),
          ),
        );
      }
    }

    final remainingTips =
        RecoveryTemplates.securityTips.length - _completedSecurityTips.length;
    if (remainingTips > 0) {
      const id = 'notif_security_habits';
      if (!_dismissedNotificationIds.contains(id)) {
        items.add(
          AppNotification(
            id: id,
            title: 'Strengthen your account security',
            body:
                '$remainingTips protection tip${remainingTips == 1 ? '' : 's'} left to reach a 100% security score.',
            severity: NotificationSeverity.info,
            target: NotificationTarget.securityTips,
            timestamp: _lastSavedAt ?? DateTime.now(),
            isRead: _readNotificationIds.contains(id),
          ),
        );
      }
    }

    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  int get unreadNotificationsCount =>
      pendingNotifications.where((item) => !item.isRead).length;

  bool get isLoaded => _isLoaded;

  Set<String> get completedSecurityTips =>
      Set<String>.unmodifiable(_completedSecurityTips);

  double get securityScore {
    final total = RecoveryTemplates.securityTips.length;
    if (total == 0) {
      return 0;
    }
    return _completedSecurityTips.length / total;
  }

  int get activeCasesCount =>
      _cases.where((item) => item.status != CaseStatus.recovered).length;

  int get recoveredCasesCount =>
      _cases.where((item) => item.status == CaseStatus.recovered).length;

  int get urgentCasesCount => _cases
      .where(
        (item) =>
            item.status != CaseStatus.recovered &&
            (item.urgency == CaseUrgency.critical || item.urgency == CaseUrgency.high),
      )
      .length;

  double get overallProgress {
    if (_cases.isEmpty) {
      return 0;
    }
    final total = _cases.fold<double>(0, (sum, item) => sum + item.progress);
    return total / _cases.length;
  }

  int get totalCompletedSteps => _cases.fold<int>(
        0,
        (sum, item) => sum + item.completedStepsCount,
      );

  int get totalStepsCount => _cases.fold<int>(
        0,
        (sum, item) => sum + item.totalStepsCount,
      );

  RecoveryCase? findCaseById(String id) {
    for (final item in _cases) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  Future<void> initialize() async {
    _themeMode = await _storage.loadThemeMode();
    _hasCompletedOnboarding = await _storage.hasCompletedOnboarding();
    final savedTips = await _storage.loadCompletedSecurityTips();
    _completedSecurityTips
      ..clear()
      ..addAll(savedTips);
    _wizardDraft = await _storage.loadWizardDraft();
    _lastSavedAt = await _storage.loadLastSavedAt();
    _notificationsEnabled = await _storage.loadNotificationsEnabled();
    final readIds = await _storage.loadReadNotificationIds();
    final dismissedIds = await _storage.loadDismissedNotificationIds();
    _readNotificationIds
      ..clear()
      ..addAll(readIds);
    _dismissedNotificationIds
      ..clear()
      ..addAll(dismissedIds);
    _currentUser = await _auth.loadActiveAccount();
    _isGuestMode = _currentUser == null && await _auth.isGuestMode();
    final storedCases = await _storage.loadCases();
    final alreadySeeded = await _storage.isSeeded();

    _cases
      ..clear()
      ..addAll(storedCases);

    if (!alreadySeeded && _cases.isEmpty) {
      _cases.addAll(_buildDemoCases());
      await _storage.saveCases(_cases);
      await _storage.markSeeded();
    }

    _sortCases();
    _isLoaded = true;
    notifyListeners();
  }

  Future<AuthResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final result = await _auth.signUp(
      fullName: fullName,
      email: email,
      password: password,
    );
    if (result.success) {
      _currentUser = result.account;
      _isGuestMode = false;
      notifyListeners();
    }
    return result;
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final result = await _auth.login(email: email, password: password);
    if (result.success) {
      _currentUser = result.account;
      _isGuestMode = false;
      notifyListeners();
    }
    return result;
  }

  Future<AuthResult> requestPasswordReset({required String email}) {
    return _auth.requestPasswordReset(email: email);
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return _auth.resetPassword(
      email: email,
      code: code,
      newPassword: newPassword,
    );
  }

  Future<void> continueAsGuest() async {
    await _auth.setGuestMode(true);
    _currentUser = null;
    _isGuestMode = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await _auth.logout();
    _currentUser = null;
    _isGuestMode = false;
    notifyListeners();
  }

  Future<AuthResult> updateProfileName(String fullName) async {
    if (_currentUser == null) {
      return const AuthResult(
        success: false,
        message: 'Sign in with a local account to edit your name.',
      );
    }
    final result = await _auth.updateProfileName(
      email: _currentUser!.email,
      fullName: fullName,
    );
    if (result.success) {
      _currentUser = result.account;
      await _recordSaved();
      notifyListeners();
    }
    return result;
  }

  Future<void> completeOnboarding() async {
    if (_hasCompletedOnboarding) {
      return;
    }
    _hasCompletedOnboarding = true;
    notifyListeners();
    await _storage.setOnboardingCompleted(true);
  }

  Future<void> resetOnboarding() async {
    _hasCompletedOnboarding = false;
    notifyListeners();
    await _storage.setOnboardingCompleted(false);
  }

  Future<void> _recordSaved() async {
    _lastSavedAt = DateTime.now();
    await _storage.saveLastSavedAt(_lastSavedAt!);
  }

  Future<void> saveWizardDraft(WizardDraft draft) async {
    _wizardDraft = draft;
    await _storage.saveWizardDraft(draft);
    await _recordSaved();
    notifyListeners();
  }

  Future<void> clearWizardDraft() async {
    _wizardDraft = null;
    await _storage.clearWizardDraft();
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    await _storage.saveNotificationsEnabled(enabled);
    notifyListeners();
  }

  Future<void> markNotificationRead(String id) async {
    if (_readNotificationIds.add(id)) {
      await _storage.saveReadNotificationIds(_readNotificationIds);
      notifyListeners();
    }
  }

  Future<void> markAllNotificationsRead() async {
    for (final item in pendingNotifications) {
      _readNotificationIds.add(item.id);
    }
    await _storage.saveReadNotificationIds(_readNotificationIds);
    notifyListeners();
  }

  Future<void> dismissNotification(String id) async {
    _dismissedNotificationIds.add(id);
    await _storage.saveDismissedNotificationIds(_dismissedNotificationIds);
    notifyListeners();
  }

  Future<void> restoreDismissedNotifications() async {
    _dismissedNotificationIds.clear();
    await _storage.saveDismissedNotificationIds(_dismissedNotificationIds);
    notifyListeners();
  }

  Future<void> toggleSecurityTip(String tipId) async {
    if (_completedSecurityTips.contains(tipId)) {
      _completedSecurityTips.remove(tipId);
    } else {
      _completedSecurityTips.add(tipId);
    }
    await _storage.saveCompletedSecurityTips(_completedSecurityTips);
    await _recordSaved();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    await _storage.saveThemeMode(mode);
    await _recordSaved();
    notifyListeners();
  }

  Future<void> toggleThemeMode({required bool currentlyDark}) {
    return setThemeMode(currentlyDark ? ThemeMode.light : ThemeMode.dark);
  }

  Future<RecoveryCase> createCase({
    required PlatformTemplate platform,
    required String accountLabel,
    required String maskedHint,
    required LockReason lockReason,
    required CaseUrgency urgency,
    required List<String> availableMethods,
    String? customPlatformName,
  }) async {
    final now = DateTime.now();
    final resolvedName = (platform.id == 'custom' &&
            customPlatformName != null &&
            customPlatformName.trim().isNotEmpty)
        ? customPlatformName.trim()
        : platform.name;

    final steps = RecoveryTemplates.buildSteps(
      platform: platform,
      reason: lockReason,
      availableMethods: availableMethods,
    );
    final appeal = RecoveryTemplates.buildAppealDraft(
      platformName: resolvedName,
      accountLabel: accountLabel.trim().isEmpty ? 'Primary account' : accountLabel.trim(),
      maskedHint: maskedHint.trim(),
      reason: lockReason,
      availableMethods: availableMethods,
    );

    final newCase = RecoveryCase(
      id: IdGenerator.create('case'),
      platformId: platform.id,
      platformName: resolvedName,
      category: platform.category,
      accountLabel: accountLabel.trim().isEmpty ? 'Primary account' : accountLabel.trim(),
      maskedHint: maskedHint.trim(),
      lockReason: lockReason,
      status: CaseStatus.inProgress,
      urgency: urgency,
      availableMethods: List<String>.from(availableMethods),
      steps: steps,
      notes: <RecoveryNote>[
        RecoveryNote(
          id: IdGenerator.create('note'),
          text: 'Created recovery plan for $resolvedName (${lockReason.label}).',
          createdAt: now,
        ),
      ],
      appealDraft: appeal,
      officialDomain: platform.officialDomain,
      officialUrl: platform.recoveryUrl,
      typicalWaitTime: platform.typicalWaitTime,
      createdAt: now,
      updatedAt: now,
    );

    _cases.insert(0, newCase);
    _wizardDraft = null;
    _sortCases();
    await _storage.saveCases(_cases);
    await _storage.clearWizardDraft();
    await _recordSaved();
    notifyListeners();
    return newCase;
  }

  Future<void> toggleStep(String caseId, String stepId) async {
    final index = _cases.indexWhere((item) => item.id == caseId);
    if (index == -1) {
      return;
    }
    final current = _cases[index];
    final updatedSteps = current.steps.map((step) {
      if (step.id == stepId) {
        return step.copyWith(isCompleted: !step.isCompleted);
      }
      return step;
    }).toList();

    final allDone = updatedSteps.isNotEmpty && updatedSteps.every((step) => step.isCompleted);
    final updatedStatus = allDone ? CaseStatus.recovered : current.status;

    _cases[index] = current.copyWith(
      steps: updatedSteps,
      status: updatedStatus,
      updatedAt: DateTime.now(),
    );
    _sortCases();
    await _storage.saveCases(_cases);
    await _recordSaved();
    notifyListeners();
  }

  Future<void> markAllSteps(String caseId, {required bool completed}) async {
    final index = _cases.indexWhere((item) => item.id == caseId);
    if (index == -1) {
      return;
    }
    final current = _cases[index];
    final updatedSteps = current.steps
        .map((step) => step.copyWith(isCompleted: completed))
        .toList();
    final updatedStatus = completed
        ? CaseStatus.recovered
        : (current.status == CaseStatus.recovered
            ? CaseStatus.inProgress
            : current.status);

    _cases[index] = current.copyWith(
      steps: updatedSteps,
      status: updatedStatus,
      updatedAt: DateTime.now(),
    );
    _sortCases();
    await _storage.saveCases(_cases);
    await _recordSaved();
    notifyListeners();
  }

  Future<void> updateStatus(String caseId, CaseStatus status) async {
    final index = _cases.indexWhere((item) => item.id == caseId);
    if (index == -1) {
      return;
    }
    final current = _cases[index];
    final now = DateTime.now();
    final updatedNotes = <RecoveryNote>[
      RecoveryNote(
        id: IdGenerator.create('note'),
        text: 'Status updated to ${status.label}.',
        createdAt: now,
      ),
      ...current.notes,
    ];
    _cases[index] = current.copyWith(
      status: status,
      notes: updatedNotes,
      updatedAt: now,
    );
    _sortCases();
    await _storage.saveCases(_cases);
    await _recordSaved();
    notifyListeners();
  }

  Future<void> addNote(String caseId, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final index = _cases.indexWhere((item) => item.id == caseId);
    if (index == -1) {
      return;
    }
    final current = _cases[index];
    final now = DateTime.now();
    final updatedNotes = <RecoveryNote>[
      RecoveryNote(
        id: IdGenerator.create('note'),
        text: trimmed,
        createdAt: now,
      ),
      ...current.notes,
    ];
    _cases[index] = current.copyWith(
      notes: updatedNotes,
      updatedAt: now,
    );
    _sortCases();
    await _storage.saveCases(_cases);
    await _recordSaved();
    notifyListeners();
  }

  Future<void> updateAppealDraft(String caseId, String draft) async {
    final index = _cases.indexWhere((item) => item.id == caseId);
    if (index == -1) {
      return;
    }
    _cases[index] = _cases[index].copyWith(
      appealDraft: draft,
      updatedAt: DateTime.now(),
    );
    await _storage.saveCases(_cases);
    await _recordSaved();
    notifyListeners();
  }

  Future<void> deleteCase(String caseId) async {
    final removed = _cases.where((item) => item.id == caseId).toList();
    if (removed.isEmpty) {
      return;
    }
    _cases.removeWhere((item) => item.id == caseId);
    notifyListeners();
    await _storage.saveCases(_cases);
  }

  Future<void> clearAllCases() async {
    _cases.clear();
    notifyListeners();
    await _storage.clearAllData();
  }

  Future<void> loadSampleCases() async {
    _cases
      ..clear()
      ..addAll(_buildDemoCases());
    _sortCases();
    notifyListeners();
    await _storage.saveCases(_cases);
    await _storage.markSeeded();
  }

  void _sortCases() {
    _cases.sort((a, b) {
      final aRecovered = a.status == CaseStatus.recovered ? 1 : 0;
      final bRecovered = b.status == CaseStatus.recovered ? 1 : 0;
      if (aRecovered != bRecovered) {
        return aRecovered.compareTo(bRecovered);
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }

  List<RecoveryCase> _buildDemoCases() {
    final now = DateTime.now();
    final google = PlatformCatalog.byId('google');
    final instagram = PlatformCatalog.byId('instagram');

    final googleSteps = RecoveryTemplates.buildSteps(
      platform: google,
      reason: LockReason.lostTwoFactor,
      availableMethods: const <String>['Recovery Email', 'Trusted Device'],
    );
    final updatedGoogleSteps = List.generate(googleSteps.length, (i) {
      return googleSteps[i].copyWith(isCompleted: i < 2);
    });

    final instagramSteps = RecoveryTemplates.buildSteps(
      platform: instagram,
      reason: LockReason.compromisedAccount,
      availableMethods: const <String>['Recovery Email', 'Recovery Phone', 'Government ID'],
    );
    final updatedInstagramSteps = List.generate(instagramSteps.length, (i) {
      return instagramSteps[i].copyWith(isCompleted: i == 0);
    });

    return <RecoveryCase>[
      RecoveryCase(
        id: 'demo_google_01',
        platformId: google.id,
        platformName: google.name,
        category: google.category,
        accountLabel: 'Primary Gmail (Sample)',
        maskedHint: 'a***@gmail.com',
        lockReason: LockReason.lostTwoFactor,
        status: CaseStatus.inProgress,
        urgency: CaseUrgency.high,
        availableMethods: const <String>['Recovery Email', 'Trusted Device'],
        steps: updatedGoogleSteps,
        notes: <RecoveryNote>[
          RecoveryNote(
            id: 'demo_note_g1',
            text: 'Sample case: checked home laptop for existing signed-in browser session.',
            createdAt: now.subtract(const Duration(hours: 3)),
          ),
        ],
        appealDraft: RecoveryTemplates.buildAppealDraft(
          platformName: google.name,
          accountLabel: 'Primary Gmail (Sample)',
          maskedHint: 'a***@gmail.com',
          reason: LockReason.lostTwoFactor,
          availableMethods: const <String>['Recovery Email', 'Trusted Device'],
        ),
        officialDomain: google.officialDomain,
        officialUrl: google.recoveryUrl,
        typicalWaitTime: google.typicalWaitTime,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      RecoveryCase(
        id: 'demo_insta_02',
        platformId: instagram.id,
        platformName: instagram.name,
        category: instagram.category,
        accountLabel: 'Creator Profile (Sample)',
        maskedHint: '@my***studio',
        lockReason: LockReason.compromisedAccount,
        status: CaseStatus.needsAction,
        urgency: CaseUrgency.critical,
        availableMethods: const <String>['Recovery Email', 'Recovery Phone', 'Government ID'],
        steps: updatedInstagramSteps,
        notes: <RecoveryNote>[
          RecoveryNote(
            id: 'demo_note_i1',
            text: 'Sample case: preparing video selfie verification inside official app.',
            createdAt: now.subtract(const Duration(minutes: 45)),
          ),
        ],
        appealDraft: RecoveryTemplates.buildAppealDraft(
          platformName: instagram.name,
          accountLabel: 'Creator Profile (Sample)',
          maskedHint: '@my***studio',
          reason: LockReason.compromisedAccount,
          availableMethods: const <String>['Recovery Email', 'Recovery Phone', 'Government ID'],
        ),
        officialDomain: instagram.officialDomain,
        officialUrl: instagram.recoveryUrl,
        typicalWaitTime: instagram.typicalWaitTime,
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(minutes: 45)),
      ),
    ];
  }
}

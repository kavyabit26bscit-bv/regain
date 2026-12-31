import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:regainid/app.dart';
import 'package:regainid/data/platform_catalog.dart';
import 'package:regainid/data/recovery_templates.dart';
import 'package:regainid/models/lock_reason.dart';
import 'package:regainid/models/recovery_case.dart';
import 'package:regainid/models/wizard_draft.dart';
import 'package:regainid/providers/regain_id_controller.dart';
import 'package:regainid/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('RecoveryTemplates', () {
    test('every supported platform provides a verified HTTPS recovery URL', () {
      final supported =
          PlatformCatalog.platforms.where((p) => p.id != 'custom').toList();
      expect(supported.length, greaterThanOrEqualTo(13));
      for (final platform in supported) {
        expect(platform.hasVerifiedHttps, isTrue, reason: platform.name);
        expect(platform.officialDomain, isNotEmpty, reason: platform.name);
        expect(
          platform.secondaryUrl.startsWith('https://'),
          isTrue,
          reason: '${platform.name} secondary URL',
        );
      }
    });

    test('builds tailored steps for compromised account', () {
      final platform = PlatformCatalog.byId('google');
      final steps = RecoveryTemplates.buildSteps(
        platform: platform,
        reason: LockReason.compromisedAccount,
        availableMethods: const <String>['Recovery Email', 'Recovery Phone'],
      );

      expect(steps.length, greaterThanOrEqualTo(6));
      expect(steps.first.isCritical, isTrue);
      expect(
        steps.any((step) => step.title.toLowerCase().contains('device safety')),
        isTrue,
      );
    });

    test('builds tailored steps for locked account', () {
      final platform = PlatformCatalog.byId('snapchat');
      final steps = RecoveryTemplates.buildSteps(
        platform: platform,
        reason: LockReason.lockedAccount,
        availableMethods: const <String>['Recovery Email'],
      );

      expect(
        steps.any((step) => step.title.toLowerCase().contains('cooldown')),
        isTrue,
      );
      final draft = RecoveryTemplates.buildAppealDraft(
        platformName: 'Snapchat',
        accountLabel: 'Main Snap',
        maskedHint: '@my***snap',
        reason: LockReason.lockedAccount,
        availableMethods: const <String>['Recovery Email'],
      );
      expect(draft, contains('currently locked'));
    });

    test('provides simple recovery instructions for every lock reason', () {
      for (final reason in LockReason.values) {
        final guide = RecoveryTemplates.simpleGuideFor(reason);
        expect(guide.steps.length, greaterThanOrEqualTo(4));
        expect(guide.quickTip, isNotEmpty);
        expect(guide.estimatedTime, isNotEmpty);
      }
    });

    test('personalizes steps and readiness score from proofs and problem', () {
      final platform = PlatformCatalog.byId('instagram');
      final steps = RecoveryTemplates.buildSteps(
        platform: platform,
        reason: LockReason.disabledAppeal,
        availableMethods: const <String>['Backup Codes', 'Trusted Device'],
      );

      expect(
        steps.any((step) => step.matchReason == 'Uses Backup Codes'),
        isTrue,
      );
      expect(
        steps.any((step) => step.matchReason == 'Uses Trusted Device'),
        isTrue,
      );
      expect(
        steps.any((step) => step.matchReason == 'For Disabled account'),
        isTrue,
      );

      final strong = RecoveryTemplates.assessReadiness(
        reason: LockReason.forgotPassword,
        availableMethods: const <String>[
          'Recovery Email',
          'Recovery Phone',
          'Backup Codes',
        ],
      );
      final weak = RecoveryTemplates.assessReadiness(
        reason: LockReason.compromisedAccount,
        availableMethods: const <String>[],
      );
      expect(strong.score, greaterThan(weak.score));
    });

    test('provides comprehensive FAQ items for help and support', () {
      expect(RecoveryTemplates.faqItems.length, greaterThanOrEqualTo(10));
      for (final faq in RecoveryTemplates.faqItems) {
        expect(faq.question, isNotEmpty);
        expect(faq.answer, isNotEmpty);
        expect(faq.category, isNotEmpty);
      }
    });

    test('builds appeal draft containing platform and masked hint', () {
      final draft = RecoveryTemplates.buildAppealDraft(
        platformName: 'GitHub',
        accountLabel: 'Work Dev',
        maskedHint: 'k***@example.com',
        reason: LockReason.lostTwoFactor,
        availableMethods: const <String>['Recovery Email'],
      );

      expect(draft, contains('GitHub'));
      expect(draft, contains('Work Dev'));
      expect(draft, contains('k***@example.com'));
      expect(draft, contains('two-factor authentication'));
    });
  });

  group('RegainIdController', () {
    test('seeds sample cases and supports create/toggle/note/delete', () async {
      final controller = RegainIdController(storageService: StorageService());
      await controller.initialize();
      expect(controller.cases.length, 2);

      final created = await controller.createCase(
        platform: PlatformCatalog.byId('github'),
        accountLabel: 'OSS Account',
        maskedHint: 'd***@github.com',
        lockReason: LockReason.lostTwoFactor,
        urgency: CaseUrgency.high,
        availableMethods: const <String>['Recovery Email'],
      );

      expect(controller.cases.length, 3);
      expect(created.completedStepsCount, 0);

      await controller.toggleStep(created.id, created.steps.first.id);
      expect(controller.findCaseById(created.id)?.completedStepsCount, 1);

      await controller.markAllSteps(created.id, completed: true);
      expect(
        controller.findCaseById(created.id)?.completedStepsCount,
        created.steps.length,
      );
      expect(controller.findCaseById(created.id)?.status, CaseStatus.recovered);

      await controller.markAllSteps(created.id, completed: false);
      expect(controller.findCaseById(created.id)?.completedStepsCount, 0);
      expect(controller.findCaseById(created.id)?.status, CaseStatus.inProgress);

      await controller.addNote(created.id, 'Submitted ticket #12345');
      expect(
        controller.findCaseById(created.id)?.notes.first.text,
        'Submitted ticket #12345',
      );

      await controller.updateStatus(created.id, CaseStatus.waiting);
      expect(controller.findCaseById(created.id)?.status, CaseStatus.waiting);

      final firstTipId = RecoveryTemplates.securityTips.first.id;
      await controller.toggleSecurityTip(firstTipId);
      expect(controller.completedSecurityTips.contains(firstTipId), isTrue);
      expect(controller.securityScore, greaterThan(0));
      expect(controller.lastSavedAt, isNotNull);

      final draft = WizardDraft(
        stepIndex: 2,
        platformId: 'snapchat',
        customPlatformName: '',
        accountLabel: 'Main Snap',
        maskedHint: '@my***snap',
        lockReason: LockReason.lockedAccount,
        urgency: CaseUrgency.high,
        availableMethods: const <String>['Recovery Email'],
        updatedAt: DateTime.now(),
      );
      await controller.saveWizardDraft(draft);
      expect(controller.wizardDraft?.platformId, 'snapchat');
      expect(controller.wizardDraft?.stepIndex, 2);

      await controller.toggleThemeMode(currentlyDark: false);
      expect(controller.themeMode, ThemeMode.dark);
      await controller.toggleThemeMode(currentlyDark: true);
      expect(controller.themeMode, ThemeMode.light);

      // Verify persistence across a fresh controller instance
      final reloaded = RegainIdController(storageService: StorageService());
      await reloaded.initialize();
      expect(reloaded.wizardDraft?.accountLabel, 'Main Snap');
      expect(reloaded.completedSecurityTips.contains(firstTipId), isTrue);
      expect(reloaded.themeMode, ThemeMode.light);
      expect(reloaded.lastSavedAt, isNotNull);

      await controller.clearWizardDraft();
      expect(controller.wizardDraft, isNull);

      expect(controller.pendingNotifications, isNotEmpty);
      final firstNotif = controller.pendingNotifications.first;
      await controller.markNotificationRead(firstNotif.id);
      expect(
        controller.pendingNotifications
            .firstWhere((n) => n.id == firstNotif.id)
            .isRead,
        isTrue,
      );
      await controller.setNotificationsEnabled(false);
      expect(controller.pendingNotifications, isEmpty);
      await controller.setNotificationsEnabled(true);
      expect(controller.pendingNotifications, isNotEmpty);

      await controller.deleteCase(created.id);
      expect(controller.findCaseById(created.id), isNull);
    });

    test('serializes and deserializes RecoveryCase cleanly', () async {
      final controller = RegainIdController(storageService: StorageService());
      await controller.initialize();
      final sample = controller.cases.first;

      final json = sample.toJson();
      final restored = RecoveryCase.fromJson(json);

      expect(restored.id, sample.id);
      expect(restored.platformName, sample.platformName);
      expect(restored.lockReason, sample.lockReason);
      expect(restored.steps.length, sample.steps.length);
      expect(restored.notes.length, sample.notes.length);
    });
  });

  testWidgets('RegainID splash screen transitions to onboarding on first launch',
      (tester) async {
    final controller = RegainIdController(storageService: StorageService());
    await controller.initialize();

    await tester.pumpWidget(RegainIdApp(controller: controller));
    expect(find.text('Recover locked accounts safely'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    expect(find.text('Recover Any Locked Account'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(controller.hasCompletedOnboarding, isTrue);
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Onboarding navigates through all feature slides',
      (tester) async {
    final controller = RegainIdController(storageService: StorageService());
    await controller.initialize();

    await tester.pumpWidget(
      RegainIdApp(
        controller: controller,
        showSplash: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Recover Any Locked Account'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Track Every Step & Proof'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Ready-to-Send Appeal Drafts'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('100% Offline & Scam-Safe'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(controller.hasCompletedOnboarding, isTrue);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Auth flow supports signup, login, and password reset',
      (tester) async {
    final controller = RegainIdController(storageService: StorageService());
    await controller.initialize();

    final created = await controller.signUp(
      fullName: 'Kavya Test',
      email: 'kavya@example.com',
      password: 'Password123',
    );
    expect(created.success, isTrue);
    expect(controller.currentUser?.email, 'kavya@example.com');

    await controller.logout();
    expect(controller.currentUser, isNull);

    final badLogin = await controller.login(
      email: 'kavya@example.com',
      password: 'WrongPassword',
    );
    expect(badLogin.success, isFalse);

    final resetRequest = await controller.requestPasswordReset(
      email: 'kavya@example.com',
    );
    expect(resetRequest.success, isTrue);
    expect(resetRequest.demoResetCode, isNotNull);

    final resetDone = await controller.resetPassword(
      email: 'kavya@example.com',
      code: resetRequest.demoResetCode!,
      newPassword: 'NewPassword456',
    );
    expect(resetDone.success, isTrue);

    final goodLogin = await controller.login(
      email: 'kavya@example.com',
      password: 'NewPassword456',
    );
    expect(goodLogin.success, isTrue);

    final renamed = await controller.updateProfileName('Kavya Updated');
    expect(renamed.success, isTrue);
    expect(controller.currentUser?.fullName, 'Kavya Updated');
  });

  testWidgets('RegainID app shell renders all four navigation destinations',
      (tester) async {
    final controller = RegainIdController(storageService: StorageService());
    await controller.initialize();

    await tester.pumpWidget(
      RegainIdApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('RegainID'), findsOneWidget);
    expect(find.textContaining('Good '), findsOneWidget);
    expect(find.text('Recovery progress'), findsOneWidget);
    expect(controller.totalStepsCount, greaterThan(0));
    expect(find.text('Gmail'), findsOneWidget);
    expect(find.text('Instagram'), findsWidgets);
    expect(find.text('Facebook'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Snapchat'), findsOneWidget);
    expect(find.text('Forgotten password'), findsOneWidget);
    expect(find.text('Hacked account'), findsOneWidget);
    expect(find.text('Locked account'), findsOneWidget);
    expect(PlatformCatalog.byId('snapchat').officialDomain, 'accounts.snapchat.com');
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Recover'), findsOneWidget);
    expect(find.text('Cases'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'GitHub');
    await tester.pumpAndSettle();
    expect(find.text('GitHub'), findsWidgets);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'scam');
    await tester.pumpAndSettle();
    expect(find.text('Spot Fake Recovery Scammers'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Recover'));
    await tester.pumpAndSettle();
    expect(find.text('Start Recovery'), findsOneWidget);

    await tester.tap(find.text('Cases'));
    await tester.pumpAndSettle();
    expect(find.text('Recovery Cases'), findsOneWidget);

    await tester.tap(find.byTooltip('Recovery history'));
    await tester.pumpAndSettle();
    expect(find.text('Recovery History'), findsOneWidget);
    expect(find.text('Activity log'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Recovery Guide'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('App information'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Official Recovery Links'));
    await tester.pumpAndSettle();
    expect(find.text('Official Recovery Links'), findsOneWidget);
    expect(find.text('Verified HTTPS Portals Only'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account Security Tips'));
    await tester.pumpAndSettle();
    expect(find.text('Account Security Tips'), findsOneWidget);
    expect(find.text('Account Protection Score'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Help & Support (FAQ)'));
    await tester.pumpAndSettle();
    expect(find.text('Help & Support'), findsOneWidget);
    expect(find.text('How can we help?'), findsOneWidget);
  });
}

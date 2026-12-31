abstract final class AppConstants {
  static const String appName = 'RegainID';
  static const String appTagline = 'Guided locked-account recovery assistant';
  static const String appVersion = '1.0.0';
  static const String packageId = 'com.example.regainid';

  static const String storageCasesKey = 'regainid.cases.v1';
  static const String storageThemeModeKey = 'regainid.theme_mode.v1';
  static const String storageSeededKey = 'regainid.seeded.v1';
  static const String storageOnboardingKey = 'regainid.onboarding_done.v1';
  static const String storageUserAccountsKey = 'regainid.auth_accounts.v1';
  static const String storageActiveSessionKey = 'regainid.auth_session.v1';
  static const String storageGuestModeKey = 'regainid.auth_guest.v1';
  static const String storageSecurityTipsKey = 'regainid.security_tips_done.v1';
  static const String storageWizardDraftKey = 'regainid.wizard_draft.v1';
  static const String storageLastSavedKey = 'regainid.last_saved_at.v1';
  static const String storageNotificationsEnabledKey =
      'regainid.notifications_enabled.v1';
  static const String storageReadNotifIdsKey = 'regainid.read_notif_ids.v1';
  static const String storageDismissedNotifIdsKey =
      'regainid.dismissed_notif_ids.v1';

  static const String privacyNotice =
      'RegainID works offline and stores only recovery checklists, masked hints, '
      'and case notes on this device. Never enter real passwords, OTP codes, PINs, '
      'or backup keys into any field.';

  static const List<String> recoveryMethods = <String>[
    'Recovery Email',
    'Recovery Phone',
    'Backup Codes',
    'Trusted Device',
    'Authenticator App',
    'Government ID',
    'Original Billing Proof',
  ];
}

import 'package:material_ui/material_ui.dart';

enum LockReason {
  forgotPassword(
    label: 'Forgotten password',
    shortLabel: 'Password',
    description: 'Cannot remember password or reset email loop is failing.',
    recommendedUrgency: 'Normal',
    icon: Icons.password_outlined,
  ),
  compromisedAccount(
    label: 'Hacked account',
    shortLabel: 'Hacked',
    description: 'Unrecognized logins, changed email/phone, or takeover.',
    recommendedUrgency: 'Critical',
    icon: Icons.gpp_bad_outlined,
  ),
  lockedAccount(
    label: 'Locked account',
    shortLabel: 'Locked',
    description: 'Temporarily or repeatedly locked after failed attempts or security hold.',
    recommendedUrgency: 'High',
    icon: Icons.lock_clock_outlined,
  ),
  lostTwoFactor(
    label: 'Lost 2FA / Authenticator',
    shortLabel: 'Lost 2FA',
    description: 'No access to authenticator app, SMS code, or security key.',
    recommendedUrgency: 'High',
    icon: Icons.phonelink_lock_outlined,
  ),
  disabledAppeal(
    label: 'Disabled or suspended',
    shortLabel: 'Disabled',
    description: 'Account locked due to automated policy check or review.',
    recommendedUrgency: 'High',
    icon: Icons.block_outlined,
  ),
  lostDeviceOrSim(
    label: 'Lost phone or SIM card',
    shortLabel: 'Lost SIM',
    description: 'Cannot receive OTP texts because device or number is gone.',
    recommendedUrgency: 'High',
    icon: Icons.sim_card_alert_outlined,
  ),
  usernameNotFound(
    label: 'Login ID / email mismatch',
    shortLabel: 'Login ID',
    description: 'Platform says account does not exist or alias changed.',
    recommendedUrgency: 'Normal',
    icon: Icons.person_search_outlined,
  );

  const LockReason({
    required this.label,
    required this.shortLabel,
    required this.description,
    required this.recommendedUrgency,
    required this.icon,
  });

  final String label;
  final String shortLabel;
  final String description;
  final String recommendedUrgency;
  final IconData icon;

  static LockReason fromName(String? value) {
    for (final reason in LockReason.values) {
      if (reason.name == value) {
        return reason;
      }
    }
    return LockReason.forgotPassword;
  }
}

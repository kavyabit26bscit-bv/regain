import 'package:material_ui/material_ui.dart';

enum PlatformCategory {
  email('Email', Icons.mail_outline),
  social('Social', Icons.forum_outlined),
  finance('Finance', Icons.account_balance_wallet_outlined),
  developer('Developer', Icons.code_outlined),
  shopping('Shopping', Icons.shopping_bag_outlined),
  messaging('Messaging', Icons.chat_bubble_outline),
  other('Other', Icons.apps_outlined);

  const PlatformCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static PlatformCategory fromName(String? value) {
    for (final category in PlatformCategory.values) {
      if (category.name == value) {
        return category;
      }
    }
    return PlatformCategory.other;
  }
}

class PlatformTemplate {
  const PlatformTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.accentColorValue,
    required this.officialDomain,
    required this.recoveryUrl,
    required this.typicalWaitTime,
    required this.supportNote,
    required this.verificationTips,
    this.secondaryUrl = '',
    this.secondaryLabel = '',
  });

  final String id;
  final String name;
  final PlatformCategory category;
  final IconData icon;
  final int accentColorValue;
  final String officialDomain;
  final String recoveryUrl;
  final String secondaryUrl;
  final String secondaryLabel;
  final String typicalWaitTime;
  final String supportNote;
  final List<String> verificationTips;

  bool get hasVerifiedHttps => recoveryUrl.startsWith('https://');

  Color get accentColor => Color(accentColorValue);
}

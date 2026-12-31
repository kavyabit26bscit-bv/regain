import 'package:material_ui/material_ui.dart';

import '../models/platform_template.dart';

abstract final class PlatformCatalog {
  static const List<PlatformTemplate> platforms = <PlatformTemplate>[
    PlatformTemplate(
      id: 'google',
      name: 'Google / Gmail',
      category: PlatformCategory.email,
      icon: Icons.mail_outline,
      accentColorValue: 0xFFDB4437,
      officialDomain: 'accounts.google.com',
      recoveryUrl: 'https://accounts.google.com/signin/recovery',
      secondaryLabel: 'Recovery troubleshooter',
      secondaryUrl: 'https://support.google.com/accounts/troubleshooter/2402620',
      typicalWaitTime: '1-5 business days',
      supportNote:
          'Google favors recovery attempts made from a previously signed-in device and familiar home or work Wi-Fi network.',
      verificationTips: <String>[
        'Use the exact browser and device where you last signed in.',
        'Avoid switching networks or using a VPN while answering prompts.',
        'Check old devices for Google Prompts before retrying SMS.',
      ],
    ),
    PlatformTemplate(
      id: 'apple',
      name: 'Apple Account',
      category: PlatformCategory.email,
      icon: Icons.phone_iphone_outlined,
      accentColorValue: 0xFF334155,
      officialDomain: 'iforgot.apple.com',
      recoveryUrl: 'https://iforgot.apple.com',
      secondaryLabel: 'Account recovery guide',
      secondaryUrl: 'https://support.apple.com/en-us/118574',
      typicalWaitTime: '24 hours - 14 days',
      supportNote:
          'Once account recovery starts, avoid using other Apple devices signed into the same account or the wait timer may cancel.',
      verificationTips: <String>[
        'Check Settings on any trusted iPad, Mac, or iPhone first.',
        'If you enter account recovery, keep your recovery phone number active.',
        'Save the confirmation SMS date so you know when the reset link arrives.',
      ],
    ),
    PlatformTemplate(
      id: 'microsoft',
      name: 'Microsoft / Outlook',
      category: PlatformCategory.email,
      icon: Icons.window_outlined,
      accentColorValue: 0xFF0078D4,
      officialDomain: 'account.live.com',
      recoveryUrl: 'https://account.live.com/acsr',
      secondaryLabel: 'Recovery form guide',
      secondaryUrl:
          'https://support.microsoft.com/en-us/account-billing/help-with-the-microsoft-account-recovery-form-b19c02d1-a782-dee6-93c3-dc8113b20c42',
      typicalWaitTime: '24 hours',
      supportNote:
          'The automated recovery form lets you submit up to 2 attempts per day; include exact past email subjects and folder names.',
      verificationTips: <String>[
        'Prepare 3-4 recent email recipients and exact subject lines.',
        'Include billing details if you bought Xbox, OneDrive, or Microsoft 365.',
        'Check the 25-character recovery code if you ever printed or saved it.',
      ],
    ),
    PlatformTemplate(
      id: 'instagram',
      name: 'Instagram',
      category: PlatformCategory.social,
      icon: Icons.camera_alt_outlined,
      accentColorValue: 0xFFC13584,
      officialDomain: 'instagram.com',
      recoveryUrl: 'https://www.instagram.com/hacked/',
      secondaryLabel: 'Disabled account help',
      secondaryUrl: 'https://help.instagram.com/374546259294234',
      typicalWaitTime: '1-7 days',
      supportNote:
          'For hacked accounts, use the in-app "Need more help?" flow to request video-selfie verification if you have photos of yourself on the profile.',
      verificationTips: <String>[
        'Search your email for security notices saying "email changed" to undo it.',
        'Record video selfies in bright, even lighting matching your profile.',
        'Warn friends not to click suspicious links sent from the account.',
      ],
    ),
    PlatformTemplate(
      id: 'facebook',
      name: 'Facebook',
      category: PlatformCategory.social,
      icon: Icons.public_outlined,
      accentColorValue: 0xFF1877F2,
      officialDomain: 'facebook.com',
      recoveryUrl: 'https://www.facebook.com/hacked',
      secondaryLabel: 'Find your account',
      secondaryUrl: 'https://www.facebook.com/login/identify',
      typicalWaitTime: '2-10 days',
      supportNote:
          'Use facebook.com/login/identify from a recognized phone or computer; ID photos are checked automatically against your profile name.',
      verificationTips: <String>[
        'Blur sensitive government numbers only if the platform says optional—keep name and photo clear.',
        'Try logging in with your old phone number or secondary email if primary changed.',
        'Review Meta Accounts Center once access is restored.',
      ],
    ),
    PlatformTemplate(
      id: 'whatsapp',
      name: 'WhatsApp',
      category: PlatformCategory.messaging,
      icon: Icons.chat_outlined,
      accentColorValue: 0xFF1DA851,
      officialDomain: 'whatsapp.com',
      recoveryUrl: 'https://www.whatsapp.com/contact',
      secondaryLabel: 'Stolen or lost account',
      secondaryUrl: 'https://faq.whatsapp.com/1131652977717250',
      typicalWaitTime: '1-3 days',
      supportNote:
          'WhatsApp accounts are tied to your phone number. If you lost your SIM, contact your mobile carrier immediately to replace the SIM before registering.',
      verificationTips: <String>[
        'Never share a 6-digit registration code with anyone—even friends.',
        'Wait out any cooldown timer instead of repeatedly requesting SMS codes.',
        'If locked by two-step PIN, wait for the 7-day reset option if no email is linked.',
      ],
    ),
    PlatformTemplate(
      id: 'snapchat',
      name: 'Snapchat',
      category: PlatformCategory.social,
      icon: Icons.bolt_rounded,
      accentColorValue: 0xFFCA8A04,
      officialDomain: 'accounts.snapchat.com',
      recoveryUrl: 'https://accounts.snapchat.com/accounts/password_reset_request',
      secondaryLabel: 'Locked account help',
      secondaryUrl: 'https://help.snapchat.com/hc/en-us/articles/7012302945940',
      typicalWaitTime: '24-48 hours',
      supportNote:
          'Temporary Snapchat locks usually lift after removing unauthorized third-party apps and waiting 24 hours before attempting to unlock via accounts.snapchat.com.',
      verificationTips: <String>[
        'Uninstall any unofficial tweaks or third-party saver apps before unlocking.',
        'Use the exact username linked to the locked account—not a display name.',
        'If permanently locked, submit a single appeal through support.snapchat.com.',
      ],
    ),
    PlatformTemplate(
      id: 'github',
      name: 'GitHub',
      category: PlatformCategory.developer,
      icon: Icons.code_outlined,
      accentColorValue: 0xFF24292F,
      officialDomain: 'github.com',
      recoveryUrl: 'https://support.github.com/contact/cannot_sign_in',
      secondaryLabel: '2FA recovery docs',
      secondaryUrl:
          'https://docs.github.com/en/authentication/securing-your-account-with-two-factor-authentication-2fa/recovering-your-account-if-you-lose-your-2fa-credentials',
      typicalWaitTime: '1-5 business days',
      supportNote:
          'GitHub Support can verify ownership using a previously linked SSH key, personal access token, or verified commit device.',
      verificationTips: <String>[
        'Search password managers or Downloads for github-recovery-codes.txt.',
        'Check if your laptop still has an authenticated SSH key or gh CLI token.',
        'Note the exact username and primary email tied to your repositories.',
      ],
    ),
    PlatformTemplate(
      id: 'linkedin',
      name: 'LinkedIn',
      category: PlatformCategory.social,
      icon: Icons.work_outline,
      accentColorValue: 0xFF0A66C2,
      officialDomain: 'linkedin.com',
      recoveryUrl: 'https://www.linkedin.com/help/linkedin/ask/TS-RHA',
      secondaryLabel: 'Restricted account help',
      secondaryUrl: 'https://www.linkedin.com/help/linkedin/answer/a1340522',
      typicalWaitTime: '2-5 business days',
      supportNote:
          'LinkedIn typically requests government ID verification via its secure portal when recovering restricted or hacked profiles.',
      verificationTips: <String>[
        'Ensure your ID photo is crisp, uncropped, and matches your profile name.',
        'Submit only once—duplicate tickets can slow review.',
        'Prepare your work email if it was previously linked to the profile.',
      ],
    ),
    PlatformTemplate(
      id: 'x',
      name: 'X (Twitter)',
      category: PlatformCategory.social,
      icon: Icons.alternate_email_outlined,
      accentColorValue: 0xFF1F2937,
      officialDomain: 'help.x.com',
      recoveryUrl: 'https://help.x.com/en/forms/account-access/regain-access',
      secondaryLabel: 'Password reset help',
      secondaryUrl:
          'https://help.x.com/en/managing-your-account/forgotten-or-lost-password-reset',
      typicalWaitTime: '2-7 business days',
      supportNote:
          'Reply directly to the automated email ticket from the address registered on the account so ownership is confirmed.',
      verificationTips: <String>[
        'Provide your exact @handle without typos.',
        'List the last date you remember having normal access.',
        'Specify whether you still control the linked email or phone number.',
      ],
    ),
    PlatformTemplate(
      id: 'amazon',
      name: 'Amazon',
      category: PlatformCategory.shopping,
      icon: Icons.shopping_cart_outlined,
      accentColorValue: 0xFFD97706,
      officialDomain: 'amazon.com',
      recoveryUrl: 'https://www.amazon.com/gp/help/customer/display.html',
      secondaryLabel: 'Reset password help',
      secondaryUrl:
          'https://www.amazon.com/gp/help/customer/display.html?nodeId=G34EUPKGBYVXNZWU',
      typicalWaitTime: '24-48 hours',
      supportNote:
          'Have recent order dates, shipping ZIP/postal code, and the last 4 digits of a saved payment card ready when contacting support.',
      verificationTips: <String>[
        'Check your bank statements for unauthorized charges right away.',
        'Do not call phone numbers from search ads—navigate via amazon.com directly.',
        'Request a temporary hold on pending orders if compromised.',
      ],
    ),
    PlatformTemplate(
      id: 'paypal',
      name: 'PayPal',
      category: PlatformCategory.finance,
      icon: Icons.account_balance_wallet_outlined,
      accentColorValue: 0xFF003087,
      officialDomain: 'paypal.com',
      recoveryUrl: 'https://www.paypal.com/authflow/password-recovery/',
      secondaryLabel: 'Account access help',
      secondaryUrl: 'https://www.paypal.com/us/cshelp/account-access',
      typicalWaitTime: '1-5 business days',
      supportNote:
          'For locked finance accounts, verify linked bank/card transactions and notify your card issuer if suspicious activity occurred.',
      verificationTips: <String>[
        'Keep a screenshot of the exact restriction message shown on screen.',
        'Never send crypto, gift cards, or wire fees to anyone promising to unlock PayPal.',
        'Prepare proof of address matching your account profile.',
      ],
    ),
    PlatformTemplate(
      id: 'discord',
      name: 'Discord',
      category: PlatformCategory.messaging,
      icon: Icons.headset_mic_outlined,
      accentColorValue: 0xFF5865F2,
      officialDomain: 'support.discord.com',
      recoveryUrl: 'https://support.discord.com/hc/en-us/requests/new',
      secondaryLabel: 'Password & 2FA help',
      secondaryUrl: 'https://support.discord.com/hc/en-us/articles/218410947',
      typicalWaitTime: '2-7 business days',
      supportNote:
          'Discord cannot disable 2FA manually without backup codes; for hacked accounts, select "Hacked Account" in the official support form.',
      verificationTips: <String>[
        'Search your computer for discord_backup_codes.txt.',
        'Submit tickets from the original email address attached to the account.',
        'Include your numeric Discord User ID if you can copy it from a friend.',
      ],
    ),
    PlatformTemplate(
      id: 'custom',
      name: 'Other / Custom Account',
      category: PlatformCategory.other,
      icon: Icons.shield_outlined,
      accentColorValue: 0xFF0F5C6E,
      officialDomain: 'official support portal',
      recoveryUrl: '',
      typicalWaitTime: '1-7 business days',
      supportNote:
          'Always verify the domain spelling and HTTPS padlock before submitting any personal verification documents.',
      verificationTips: <String>[
        'Find the official "Help" or "Account Recovery" link from the app store listing.',
        'Gather your signup email, last login date, and any payment receipt.',
        'Document every support ticket number inside your RegainID case notes.',
      ],
    ),
  ];

  static PlatformTemplate byId(String id) {
    for (final platform in platforms) {
      if (platform.id == id) {
        return platform;
      }
    }
    return platforms.last;
  }

  static List<PlatformTemplate> byCategory(PlatformCategory? category) {
    if (category == null) {
      return platforms;
    }
    return platforms.where((platform) => platform.category == category).toList();
  }
}

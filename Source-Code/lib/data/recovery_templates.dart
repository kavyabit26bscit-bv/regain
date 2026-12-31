import '../models/lock_reason.dart';
import '../models/platform_template.dart';
import '../models/recovery_step.dart';
import '../utils/id_generator.dart';

class GuideArticle {
  const GuideArticle({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.points,
    this.isWarning = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final List<String> points;
  final bool isWarning;
}

class AppealTemplateItem {
  const AppealTemplateItem({
    required this.id,
    required this.title,
    required this.scenario,
    required this.body,
  });

  final String id;
  final String title;
  final String scenario;
  final String body;
}

class SimpleInstruction {
  const SimpleInstruction({
    required this.title,
    required this.summary,
  });

  final String title;
  final String summary;
}

class SecurityTip {
  const SecurityTip({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.impact,
  });

  final String id;
  final String title;
  final String summary;
  final String category;
  final String impact;
}

class FaqItem {
  const FaqItem({
    required this.id,
    required this.question,
    required this.answer,
    required this.category,
  });

  final String id;
  final String question;
  final String answer;
  final String category;
}

class ProblemQuickGuide {
  const ProblemQuickGuide({
    required this.steps,
    required this.quickTip,
    required this.estimatedTime,
  });

  final List<SimpleInstruction> steps;
  final String quickTip;
  final String estimatedTime;
}

class RecoveryReadiness {
  const RecoveryReadiness({
    required this.label,
    required this.summary,
    required this.score,
  });

  final String label;
  final String summary;
  final double score; // 0.0 to 1.0
}

abstract final class RecoveryTemplates {
  static RecoveryReadiness assessReadiness({
    required LockReason reason,
    required List<String> availableMethods,
  }) {
    var score = 0.25;
    if (availableMethods.contains('Recovery Email')) score += 0.20;
    if (availableMethods.contains('Recovery Phone')) score += 0.15;
    if (availableMethods.contains('Backup Codes')) score += 0.25;
    if (availableMethods.contains('Trusted Device')) score += 0.18;
    if (availableMethods.contains('Authenticator App')) score += 0.15;
    if (availableMethods.contains('Government ID')) score += 0.15;
    if (availableMethods.contains('Original Billing Proof')) score += 0.12;

    if (reason == LockReason.compromisedAccount ||
        reason == LockReason.disabledAppeal) {
      score -= 0.12;
    } else if (reason == LockReason.lostTwoFactor &&
        !availableMethods.contains('Backup Codes')) {
      score -= 0.10;
    }

    final clamped = score.clamp(0.15, 0.98);
    if (clamped >= 0.72) {
      return RecoveryReadiness(
        label: 'Strong recovery odds',
        summary: 'You have multiple trusted proofs ready for fast verification.',
        score: clamped,
      );
    }
    if (clamped >= 0.45) {
      return RecoveryReadiness(
        label: 'Moderate recovery odds',
        summary:
            'Follow every step carefully and avoid repeating requests to keep your review on track.',
        score: clamped,
      );
    }
    return RecoveryReadiness(
      label: 'Manual review likely',
      summary:
          'Limited proofs selected—prepare extra account history details for your support appeal.',
      score: clamped,
    );
  }
  static ProblemQuickGuide simpleGuideFor(LockReason reason) {
    return switch (reason) {
      LockReason.forgotPassword => const ProblemQuickGuide(
          estimatedTime: '5-10 min',
          quickTip:
              'Avoid guessing passwords more than 3 times so you do not trigger an extra lockout timer.',
          steps: <SimpleInstruction>[
            SimpleInstruction(
              title: 'Check saved passwords first',
              summary: 'Look in your browser autofill or phone password manager before resetting.',
            ),
            SimpleInstruction(
              title: 'Open the official reset page',
              summary: 'Type the platform address directly and tap "Forgot password".',
            ),
            SimpleInstruction(
              title: 'Use your recovery email or phone',
              summary: 'Check Inbox, Spam, and Promotions for the one-time reset link or code.',
            ),
            SimpleInstruction(
              title: 'Create a fresh strong password',
              summary: 'Pick a unique passphrase you do not use on any other website.',
            ),
          ],
        ),
      LockReason.compromisedAccount => const ProblemQuickGuide(
          estimatedTime: '15-25 min',
          quickTip:
              'Recover your main email account first—attackers often use it to block password resets.',
          steps: <SimpleInstruction>[
            SimpleInstruction(
              title: 'Move to a clean device',
              summary: 'Use a trusted phone or computer without suspicious apps or extensions.',
            ),
            SimpleInstruction(
              title: 'Undo unauthorized email changes',
              summary: 'Search your inbox for "email changed" alerts and tap "Not me" immediately.',
            ),
            SimpleInstruction(
              title: 'Secure your email and change passwords',
              summary: 'Update passwords and sign out of all unknown active sessions.',
            ),
            SimpleInstruction(
              title: 'Report account takeover officially',
              summary: 'Use the platform hacked-account form and save your ticket number.',
            ),
          ],
        ),
      LockReason.lockedAccount => const ProblemQuickGuide(
          estimatedTime: '10-15 min (+ cooldown)',
          quickTip:
              'Repeatedly requesting SMS codes resets the cooldown timer and keeps you locked out longer.',
          steps: <SimpleInstruction>[
            SimpleInstruction(
              title: 'Stop trying to log in',
              summary: 'Read the exact lockout message and note how long you need to wait.',
            ),
            SimpleInstruction(
              title: 'Turn off VPN or proxy apps',
              summary: 'Switch to your normal home Wi-Fi and a device you previously used.',
            ),
            SimpleInstruction(
              title: 'Complete the security check once',
              summary: 'Follow the official prompt (email code, CAPTCHA, or ID check) after cooldown.',
            ),
            SimpleInstruction(
              title: 'Save a follow-up reminder',
              summary: 'Log the unlock time in RegainID Case Notes before submitting an appeal.',
            ),
          ],
        ),
      LockReason.lostTwoFactor => const ProblemQuickGuide(
          estimatedTime: '10-20 min',
          quickTip:
              'Search your laptop downloads or cloud notes for "backup_codes" or "recovery-codes".',
          steps: <SimpleInstruction>[
            SimpleInstruction(
              title: 'Look for saved backup codes',
              summary: 'Check printed sheets, password vaults, or text files from when you enabled 2FA.',
            ),
            SimpleInstruction(
              title: 'Check already signed-in devices',
              summary: 'An old laptop, tablet, or browser may still let you approve a prompt.',
            ),
            SimpleInstruction(
              title: 'Request an official 2FA reset',
              summary: 'Choose "Try another way" to submit identity proof through the official portal.',
            ),
            SimpleInstruction(
              title: 'Save new backup codes immediately',
              summary: 'Once access returns, store fresh offline recovery codes in a safe place.',
            ),
          ],
        ),
      LockReason.disabledAppeal => const ProblemQuickGuide(
          estimatedTime: '15 min (+ review wait)',
          quickTip:
              'Send one polite, clear appeal—multiple duplicate tickets can slow down review.',
          steps: <SimpleInstruction>[
            SimpleInstruction(
              title: 'Read the exact reason notice',
              summary: 'Take a screenshot of the disabled message (hide any passwords or codes).',
            ),
            SimpleInstruction(
              title: 'Gather calm ownership proof',
              summary: 'Prepare your signup email, full name, and ID only if requested officially.',
            ),
            SimpleInstruction(
              title: 'Use the appeal template',
              summary: 'Copy a polite message explaining you use the account legitimately.',
            ),
            SimpleInstruction(
              title: 'Track your ticket wait time',
              summary: 'Record the ticket ID in RegainID and reply only to the official email thread.',
            ),
          ],
        ),
      LockReason.lostDeviceOrSim => const ProblemQuickGuide(
          estimatedTime: '20-40 min',
          quickTip:
              'Contact your mobile carrier right away so nobody else can reuse your old SIM for SMS codes.',
          steps: <SimpleInstruction>[
            SimpleInstruction(
              title: 'Freeze or replace your SIM',
              summary: 'Ask your carrier to deactivate the lost SIM and issue a replacement on the same number.',
            ),
            SimpleInstruction(
              title: 'Use email or backup codes temporarily',
              summary: 'Switch to "Try another way" during sign-in if email or trusted devices work.',
            ),
            SimpleInstruction(
              title: 'Sign out the lost phone remotely',
              summary: 'Remove the missing device from active sessions once you are back in.',
            ),
            SimpleInstruction(
              title: 'Move 2FA to an authenticator app',
              summary: 'After recovery, avoid relying only on SMS codes for important accounts.',
            ),
          ],
        ),
      LockReason.usernameNotFound => const ProblemQuickGuide(
          estimatedTime: '5-12 min',
          quickTip:
              'Check old welcome emails or receipts across every Gmail, Outlook, or work inbox you own.',
          steps: <SimpleInstruction>[
            SimpleInstruction(
              title: 'Search all email inboxes',
              summary: 'Look for the platform name to find your exact signup email or @username.',
            ),
            SimpleInstruction(
              title: 'Check spelling and alternate aliases',
              summary: 'Verify dots, typos, phone country codes, or school/work domains.',
            ),
            SimpleInstruction(
              title: 'Use "Find my account" tools',
              summary: 'Most platforms let you search by linked phone number or recovery email.',
            ),
            SimpleInstruction(
              title: 'Check for takeover notices',
              summary: 'If your login disappeared suddenly, follow the hacked-account instructions.',
            ),
          ],
        ),
    };
  }

  static List<RecoveryStep> buildSteps({
    required PlatformTemplate platform,
    required LockReason reason,
    required List<String> availableMethods,
  }) {
    final steps = <RecoveryStep>[];

    void addStep({
      required String title,
      required String description,
      required String tip,
      required int minutes,
      bool isCritical = false,
      String matchReason = '',
    }) {
      steps.add(
        RecoveryStep(
          id: IdGenerator.create('step'),
          title: title,
          description: description,
          tip: tip,
          estimatedMinutes: minutes,
          isCritical: isCritical,
          matchReason: matchReason,
        ),
      );
    }

    // 1. Always start with anti-phishing & environment prep
    addStep(
      title: 'Open the official ${platform.name} recovery page',
      description:
          'Navigate manually to ${platform.officialDomain} instead of clicking links from unexpected emails or texts.',
      tip: platform.supportNote,
      minutes: 3,
      isCritical: true,
      matchReason: platform.name.split(' / ').first,
    );

    if (reason == LockReason.compromisedAccount) {
      addStep(
        title: 'Run a quick device safety check',
        description:
            'Scan your phone/PC for unknown browser extensions, remote-access apps, or suspicious downloads before entering new credentials.',
        tip: 'If you suspect malware, perform recovery from a clean secondary device.',
        minutes: 8,
        isCritical: true,
        matchReason: 'For Hacked account',
      );
      addStep(
        title: 'Secure your linked recovery email first',
        description:
            'If your primary email was reused or accessed, change its password and verify forwarding rules are empty.',
        tip: 'Attackers often add hidden email filters to delete security alerts.',
        minutes: 6,
        isCritical: true,
        matchReason: 'For Hacked account',
      );
    }

    if (reason == LockReason.lostTwoFactor) {
      addStep(
        title: 'Search for saved backup or recovery codes',
        description:
            'Check your password manager, printed folders, or cloud notes for 8-digit or 16-character emergency codes.',
        tip: platform.verificationTips.first,
        minutes: 7,
        isCritical: true,
        matchReason: 'For Lost 2FA',
      );
      addStep(
        title: 'Check secondary signed-in devices',
        description:
            'Open ${platform.name} on any laptop, tablet, or browser still signed in to approve a prompt or export recovery codes.',
        tip: 'Do not clear browser cookies on an old trusted device while recovering.',
        minutes: 5,
        matchReason: 'For Lost 2FA',
      );
    }

    if (reason == LockReason.lostDeviceOrSim) {
      addStep(
        title: 'Request a replacement SIM or number freeze',
        description:
            'Contact your mobile carrier to deactivate the lost SIM and issue a replacement on the same phone number.',
        tip: 'Bring photo ID to your carrier store so SMS OTPs resume safely.',
        minutes: 15,
        isCritical: true,
        matchReason: 'For Lost SIM',
      );
    }

    if (reason == LockReason.lockedAccount) {
      addStep(
        title: 'Pause login retries and check cooldown timer',
        description:
            'Stop entering passwords or requesting OTPs immediately so the automated security lock does not extend.',
        tip: 'Note the exact lockout message and wait time shown on screen in Case Notes.',
        minutes: 3,
        isCritical: true,
        matchReason: 'For Locked account',
      );
      addStep(
        title: 'Retry from a recognized device and Wi-Fi',
        description:
            'Turn off VPNs or proxy apps and sign in using the device/network where you normally use ${platform.name}.',
        tip: 'New IP locations often trigger repeated automated lockouts.',
        minutes: 4,
        matchReason: 'For Locked account',
      );
    }

    if (reason == LockReason.disabledAppeal) {
      addStep(
        title: 'Capture the exact suspension notice',
        description:
            'Save a screenshot of the disabled reason shown by ${platform.name} (keep passwords and OTPs hidden).',
        tip: 'Quote the policy notice calmly in your appeal so reviewers can locate your case faster.',
        minutes: 4,
        isCritical: true,
        matchReason: 'For Disabled account',
      );
    }

    if (reason == LockReason.forgotPassword) {
      addStep(
        title: 'Verify browser autofill & password manager',
        description:
            'Check saved logins in Chrome, Safari, Android Credential Manager, or your password vault before triggering lockouts.',
        tip: 'Avoid guessing more than 3 times to prevent temporary cooldown locks.',
        minutes: 4,
        matchReason: 'For Forgotten password',
      );
    }

    if (reason == LockReason.usernameNotFound) {
      addStep(
        title: 'Search old inbox receipts for your login ID',
        description:
            'Search secondary email accounts for welcome messages, receipts, or verification notices from ${platform.name}.',
        tip: 'Check for typos, dots in Gmail addresses, or alternate work/school domains.',
        minutes: 6,
        matchReason: 'For Login ID mismatch',
      );
    }

    if (availableMethods.contains('Backup Codes')) {
      addStep(
        title: 'Use a single unused backup code',
        description:
            'Choose "Try another way" during sign-in and enter one emergency backup code to bypass the blocked check.',
        tip: 'Mark used codes so you know which ones remain valid.',
        minutes: 3,
        isCritical: true,
        matchReason: 'Uses Backup Codes',
      );
    }

    if (availableMethods.contains('Trusted Device')) {
      addStep(
        title: 'Approve sign-in from your trusted device',
        description:
            'Unlock your previously signed-in phone, tablet, or laptop and watch for an official verification prompt.',
        tip: 'Keep Wi-Fi enabled on the trusted device so push prompts arrive immediately.',
        minutes: 3,
        matchReason: 'Uses Trusted Device',
      );
    }

    if (availableMethods.contains('Authenticator App') &&
        reason != LockReason.lostTwoFactor) {
      addStep(
        title: 'Enter a fresh 6-digit authenticator code',
        description:
            'Open your authenticator app and wait for a new timer cycle before typing the code on ${platform.name}.',
        tip: 'Ensure your phone date and time are set to Automatic to prevent code mismatches.',
        minutes: 2,
        matchReason: 'Uses Authenticator App',
      );
    }

    if (availableMethods.contains('Recovery Email')) {
      addStep(
        title: 'Request reset via recovery email',
        description:
            'Trigger the one-time link to your linked recovery email and inspect Inbox, Spam, and Promotions folders.',
        tip: 'Wait 5 minutes before requesting another email so the previous token is not invalidated.',
        minutes: 5,
        matchReason: 'Uses Recovery Email',
      );
    }

    if (availableMethods.contains('Recovery Phone') && reason != LockReason.lostDeviceOrSim) {
      addStep(
        title: 'Verify with SMS or voice callback',
        description:
            'Select your masked recovery phone number and complete the verification prompt on a strong cellular signal.',
        tip: 'Never share a verification code with any caller or chat message.',
        minutes: 4,
        matchReason: 'Uses Recovery Phone',
      );
    }

    if (availableMethods.contains('Government ID') || reason == LockReason.disabledAppeal) {
      addStep(
        title: 'Prepare ownership proof for support review',
        description:
            'Take a clear, glare-free photo of your ID or collect account creation date, prior emails, and device model details.',
        tip: 'Use natural lighting against a dark flat surface with all 4 corners visible.',
        minutes: 10,
        isCritical: true,
        matchReason: availableMethods.contains('Government ID')
            ? 'Uses Government ID'
            : 'For Disabled account',
      );
    }

    if (availableMethods.contains('Original Billing Proof')) {
      addStep(
        title: 'Gather a past receipt or transaction date',
        description:
            'Locate one legitimate subscription invoice or order confirmation matching the locked account.',
        tip: 'Never send full card numbers—only date, merchant, amount, and last 4 digits if asked.',
        minutes: 6,
        matchReason: 'Uses Billing Proof',
      );
    }

    // Appeal / ticket submission step
    addStep(
      title: reason == LockReason.disabledAppeal
          ? 'Submit a clear, calm policy appeal'
          : 'Submit official recovery form or ticket',
      description:
          'Paste your customized appeal draft from RegainID, record the ticket ID in Case Notes, and submit only once.',
      tip: 'Expected review time: ${platform.typicalWaitTime}. Duplicate tickets can reset your queue position.',
      minutes: 8,
      isCritical: true,
      matchReason: 'Tailored appeal',
    );

    // Post-recovery hardening
    addStep(
      title: 'Harden account security after regaining access',
      description:
          'Set a unique strong password, sign out unknown sessions, revoke suspicious third-party apps, and store fresh backup codes.',
      tip: 'Update your recovery email and phone number while logged in.',
      minutes: 10,
      matchReason: 'Post-recovery safety',
    );

    return steps;
  }

  static String buildAppealDraft({
    required String platformName,
    required String accountLabel,
    required String maskedHint,
    required LockReason reason,
    required List<String> availableMethods,
  }) {
    final hintText = maskedHint.trim().isEmpty ? '[add masked email or @handle]' : maskedHint.trim();
    final proofList = availableMethods.isEmpty
        ? 'account creation details and previously used device information'
        : availableMethods.join(', ');

    final problemLine = switch (reason) {
      LockReason.forgotPassword =>
        'I am unable to regain access after forgetting my password, and the standard reset flow has not restored sign-in.',
      LockReason.lostTwoFactor =>
        'I still control my credentials, but I have lost access to my two-factor authentication method and need assistance verifying my identity to reset 2FA.',
      LockReason.compromisedAccount =>
        'I believe my account was accessed without authorization and my login or recovery details may have been altered.',
      LockReason.lockedAccount =>
        'My account is currently locked due to a security hold or repeated sign-in attempts. I am the rightful owner and need help unlocking access safely.',
      LockReason.disabledAppeal =>
        'My account was recently locked/disabled unexpectedly. I respectfully request a manual review because I rely on this account for legitimate personal/work use.',
      LockReason.lostDeviceOrSim =>
        'I lost access to my phone/SIM card and can no longer receive verification codes on the linked number.',
      LockReason.usernameNotFound =>
        'I am unable to locate or sign into my existing account using my usual login identifier.',
    };

    return '''Subject: Account Recovery Request – $platformName ($accountLabel)

Hello $platformName Support Team,

I am writing to request assistance recovering access to my account "$accountLabel" ($hintText).

Issue Summary:
$problemLine

Verification Ready:
I can verify ownership using: $proofList. I am also able to confirm the approximate location, device type, and recent account activity from before the lockout.

I have not shared my password or verification codes with anyone. Please let me know the next secure step inside your official portal to confirm my identity and restore access.

Thank you for your time and help.

Best regards,
[Your Full Name]
[Contact Email]''';
  }

  static const List<GuideArticle> guideArticles = <GuideArticle>[
    GuideArticle(
      id: 'before_appeal',
      title: 'Before You Submit an Appeal',
      subtitle: 'Increase your approval odds on the first try',
      category: 'Checklists',
      points: <String>[
        'Use a familiar phone, computer, and home Wi-Fi network whenever possible.',
        'Turn off VPNs or private relays during automated ownership verification.',
        'Submit one complete, polite ticket—duplicate requests can delay queue review.',
        'Save your ticket ID and submission timestamp in RegainID Case Notes.',
      ],
    ),
    GuideArticle(
      id: 'prove_ownership',
      title: 'What Counts as Strong Proof',
      subtitle: 'Prepare details platforms actually verify',
      category: 'Checklists',
      points: <String>[
        'Exact account creation month/year and previously linked email addresses.',
        'Recent legitimate email subject lines, order dates, or workspace names.',
        'Screenshots of official lockout notices (never include passwords or OTPs).',
        'A clear photo of government ID only on the verified official HTTPS portal.',
      ],
    ),
    GuideArticle(
      id: 'anti_scam',
      title: 'Spot Fake Recovery Scammers',
      subtitle: 'Never pay anyone promising instant unlocks',
      category: 'Safety',
      isWarning: true,
      points: <String>[
        'No legitimate support team accepts gift cards, crypto, or direct transfers.',
        'Ignore DMs on Instagram, X, WhatsApp, or Reddit claiming a "hacker can unlock it".',
        'Verify domain spelling letter by letter (watch for g00gle, paypa1, app1e).',
        'Never share 6-digit SMS codes or remote-access tools like AnyDesk with strangers.',
      ],
    ),
    GuideArticle(
      id: 'post_recovery',
      title: 'First 15 Minutes After Recovery',
      subtitle: 'Lock attackers out permanently',
      category: 'Safety',
      points: <String>[
        'Change password to a unique 14+ character passphrase saved in a password manager.',
        'Force sign-out of all active sessions and unknown devices.',
        'Check email forwarding rules, linked phones, and connected third-party apps.',
        'Generate new 2FA backup codes and store them offline safely.',
      ],
    ),
    GuideArticle(
      id: 'cooldown_tips',
      title: 'Handling Cooldown Timers',
      subtitle: 'Why waiting beats retrying repeatedly',
      category: 'Checklists',
      points: <String>[
        'Repeated failed OTP or password attempts extend lockouts from hours to days.',
        'On Apple and Google recovery holds, avoid signing in elsewhere until notified.',
        'Set a calm follow-up note with the exact date the timer expires.',
      ],
    ),
  ];

  static const List<SecurityTip> securityTips = <SecurityTip>[
    SecurityTip(
      id: 'tip_2fa_app',
      title: 'Use passkeys or an authenticator app',
      summary:
          'Prefer passkeys or TOTP apps over SMS codes—they protect you even if an attacker hijacks your phone number.',
      category: 'Authentication',
      impact: 'High impact',
    ),
    SecurityTip(
      id: 'tip_unique_passwords',
      title: 'Never reuse passwords across apps',
      summary:
          'Use a unique 14+ character passphrase for every account and store them inside a trusted password manager.',
      category: 'Passwords',
      impact: 'High impact',
    ),
    SecurityTip(
      id: 'tip_backup_codes',
      title: 'Save offline 2FA backup codes',
      summary:
          'Print or store encrypted recovery codes offline so losing your phone never locks you out of email or banking.',
      category: 'Recovery',
      impact: 'High impact',
    ),
    SecurityTip(
      id: 'tip_check_urls',
      title: 'Verify official domains before login',
      summary:
          'Check spelling character by character for lookalike phishing links like g00gle, paypa1, or fake support DMs.',
      category: 'Phishing',
      impact: 'Critical',
    ),
    SecurityTip(
      id: 'tip_carrier_pin',
      title: 'Set a SIM / carrier port-out PIN',
      summary:
          'Contact your mobile carrier to enable a transfer lock PIN so nobody can swap your number to another SIM.',
      category: 'Mobile',
      impact: 'High impact',
    ),
    SecurityTip(
      id: 'tip_email_filters',
      title: 'Audit email forwarding & filters',
      summary:
          'Check your email settings for unknown forwarding addresses or rules that auto-delete security alert messages.',
      category: 'Email',
      impact: 'High impact',
    ),
    SecurityTip(
      id: 'tip_audit_sessions',
      title: 'Review active sessions every 90 days',
      summary:
          'Sign out old phones, shared PCs, and revoke third-party apps that no longer need access to your profile.',
      category: 'Privacy',
      impact: 'Medium impact',
    ),
    SecurityTip(
      id: 'tip_update_recovery',
      title: 'Keep recovery email & phone current',
      summary:
          'Replace old school/work emails and expired phone numbers before you actually need an urgent password reset.',
      category: 'Recovery',
      impact: 'Medium impact',
    ),
  ];

  static const List<FaqItem> faqItems = <FaqItem>[
    FaqItem(
      id: 'faq_passwords',
      question: 'Does RegainID ever ask for or store my real passwords?',
      answer:
          'No. RegainID works offline and stores only recovery checklists, masked hints (like k***@gmail.com), and notes on your device. Never enter real passwords, OTP codes, PINs, or backup keys into any case field.',
      category: 'Security',
    ),
    FaqItem(
      id: 'faq_unlock_direct',
      question: 'Can RegainID directly unlock my account for me?',
      answer:
          'No independent app can directly unlock accounts on Google, Meta, Apple, WhatsApp, or Snapchat. RegainID guides you through the exact official recovery process, gives you personalized checklists, appeal drafts, and verified HTTPS portal links.',
      category: 'Recovery',
    ),
    FaqItem(
      id: 'faq_wait_time',
      question: 'How long does recovering a locked account usually take?',
      answer:
          'Simple password resets take minutes. Disabled appeals, hacked accounts, or lost 2FA reviews usually take 1–7 business days. Apple Account recovery holds can take up to 14 days depending on security checks.',
      category: 'Recovery',
    ),
    FaqItem(
      id: 'faq_scam_dms',
      question: 'Someone DMed me offering to unlock my account for a fee. Is it real?',
      answer:
          'No—that is a common recovery scam. Legitimate support teams never contact you via DMs or accept gift cards, cryptocurrency, or direct money transfers. Use only the official HTTPS links listed inside RegainID.',
      category: 'Security',
    ),
    FaqItem(
      id: 'faq_official_url',
      question: 'Why should I double-check the official recovery website URL?',
      answer:
          'Phishing pages often mimic real logos using lookalike spelling (such as g00gle or paypa1). Checking the exact domain prevents attackers from stealing your credentials during recovery.',
      category: 'Security',
    ),
    FaqItem(
      id: 'faq_lost_2fa_phone',
      question: 'What if I lost both my phone and my 2FA backup codes?',
      answer:
          'Start by checking any previously signed-in laptop or tablet. If none are available, contact your carrier to replace your SIM (if SMS works) or use the official identity-verification appeal form with your original email.',
      category: 'Recovery',
    ),
    FaqItem(
      id: 'faq_autosave',
      question: 'Is my recovery progress saved automatically?',
      answer:
          'Yes! Checked steps, case notes, appeal drafts, security tips, and even unfinished Recovery Wizard drafts are saved automatically in local device storage.',
      category: 'App & Data',
    ),
    FaqItem(
      id: 'faq_local_reset',
      question: 'How do I reset my local RegainID app password?',
      answer:
          'On the Sign In screen, tap "Forgot password?", enter your registered email, and use the generated 6-digit offline demo verification code to set a new local password.',
      category: 'Account',
    ),
    FaqItem(
      id: 'faq_appeals',
      question: 'Where do I find copyable appeal messages?',
      answer:
          'Every recovery case generates a custom draft inside its "Appeal" tab. You can also browse general appeal templates inside the Guide tab or via the Home search bar.',
      category: 'Recovery',
    ),
    FaqItem(
      id: 'faq_clear_data',
      question: 'How can I delete all saved cases and reset the app?',
      answer:
          'Go to the Guide tab, scroll to "Appearance & local data", and tap "Clear data". This permanently deletes all recovery cases and notes stored on this device.',
      category: 'App & Data',
    ),
  ];

  static const List<AppealTemplateItem> appealLibrary = <AppealTemplateItem>[
    AppealTemplateItem(
      id: 'tpl_hacked',
      title: 'Hacked Account Escalation',
      scenario: 'Use when email, phone, or password was changed by someone else.',
      body: '''Subject: Urgent – Unauthorized Access / Account Takeover

Hello Support Team,

My account ([email/handle]) was accessed without my permission on approximately [Date]. I received notice that my credentials or recovery details were changed and I am now locked out.

I still have access to [original email / phone / billing proof] and can verify my identity immediately. Please freeze unauthorized changes and send official recovery instructions.

Thank you,
[Your Name]''',
    ),
    AppealTemplateItem(
      id: 'tpl_disabled',
      title: 'Polite Disabled-Account Appeal',
      scenario: 'Use for automated suspensions or false-positive flags.',
      body: '''Subject: Request for Review – Disabled Account ([email/handle])

Hello Support Team,

I noticed that my account ([email/handle]) was disabled on [Date]. I believe this may be an automated error or false positive.

I use this account legitimately for [personal / work / study purpose] and aim to follow all platform guidelines. Could a specialist please review the decision and advise if any verification document is needed?

Thank you for your assistance,
[Your Name]''',
    ),
    AppealTemplateItem(
      id: 'tpl_2fa',
      title: 'Lost 2FA / Backup Reset',
      scenario: 'Use when you know your password but lost your phone or authenticator.',
      body: '''Subject: Identity Verification to Reset Two-Factor Authentication

Hello Support Team,

I am unable to complete two-factor authentication for [email/handle] because I no longer have access to my [authenticator app / phone number / hardware key] and do not have my backup codes available.

I am ready to complete official identity verification using [recovery email / government ID / trusted device history]. Please share the secure verification link.

Best regards,
[Your Name]''',
    ),
  ];
}

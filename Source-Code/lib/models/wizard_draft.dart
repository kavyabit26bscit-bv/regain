import 'lock_reason.dart';
import 'recovery_case.dart';

class WizardDraft {
  const WizardDraft({
    required this.stepIndex,
    required this.platformId,
    required this.customPlatformName,
    required this.accountLabel,
    required this.maskedHint,
    required this.lockReason,
    required this.urgency,
    required this.availableMethods,
    required this.updatedAt,
  });

  final int stepIndex;
  final String platformId;
  final String customPlatformName;
  final String accountLabel;
  final String maskedHint;
  final LockReason lockReason;
  final CaseUrgency urgency;
  final List<String> availableMethods;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'stepIndex': stepIndex,
      'platformId': platformId,
      'customPlatformName': customPlatformName,
      'accountLabel': accountLabel,
      'maskedHint': maskedHint,
      'lockReason': lockReason.name,
      'urgency': urgency.name,
      'availableMethods': availableMethods,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory WizardDraft.fromJson(Map<String, dynamic> json) {
    final rawMethods =
        json['availableMethods'] as List<dynamic>? ?? const <dynamic>[];
    final rawUpdated = json['updatedAt'] as String?;

    return WizardDraft(
      stepIndex: ((json['stepIndex'] as num?)?.toInt() ?? 0).clamp(0, 3),
      platformId: json['platformId'] as String? ?? 'google',
      customPlatformName: json['customPlatformName'] as String? ?? '',
      accountLabel: json['accountLabel'] as String? ?? '',
      maskedHint: json['maskedHint'] as String? ?? '',
      lockReason: LockReason.fromName(json['lockReason'] as String?),
      urgency: CaseUrgency.fromName(json['urgency'] as String?),
      availableMethods: rawMethods.map((item) => item.toString()).toList(),
      updatedAt: rawUpdated != null
          ? (DateTime.tryParse(rawUpdated) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

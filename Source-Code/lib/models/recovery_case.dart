import 'lock_reason.dart';
import 'platform_template.dart';
import 'recovery_note.dart';
import 'recovery_step.dart';

enum CaseStatus {
  needsAction('Needs action'),
  inProgress('In progress'),
  waiting('Waiting review'),
  recovered('Recovered');

  const CaseStatus(this.label);

  final String label;

  static CaseStatus fromName(String? value) {
    for (final status in CaseStatus.values) {
      if (status.name == value) {
        return status;
      }
    }
    return CaseStatus.inProgress;
  }
}

enum CaseUrgency {
  normal('Normal'),
  high('High'),
  critical('Critical');

  const CaseUrgency(this.label);

  final String label;

  static CaseUrgency fromName(String? value) {
    for (final urgency in CaseUrgency.values) {
      if (urgency.name == value) {
        return urgency;
      }
    }
    return CaseUrgency.normal;
  }
}

class RecoveryCase {
  const RecoveryCase({
    required this.id,
    required this.platformId,
    required this.platformName,
    required this.category,
    required this.accountLabel,
    required this.maskedHint,
    required this.lockReason,
    required this.status,
    required this.urgency,
    required this.availableMethods,
    required this.steps,
    required this.notes,
    required this.appealDraft,
    required this.officialDomain,
    required this.officialUrl,
    required this.typicalWaitTime,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String platformId;
  final String platformName;
  final PlatformCategory category;
  final String accountLabel;
  final String maskedHint;
  final LockReason lockReason;
  final CaseStatus status;
  final CaseUrgency urgency;
  final List<String> availableMethods;
  final List<RecoveryStep> steps;
  final List<RecoveryNote> notes;
  final String appealDraft;
  final String officialDomain;
  final String officialUrl;
  final String typicalWaitTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get completedStepsCount => steps.where((step) => step.isCompleted).length;

  int get totalStepsCount => steps.length;

  double get progress {
    if (steps.isEmpty) {
      return 0;
    }
    return completedStepsCount / steps.length;
  }

  int get remainingMinutes => steps
      .where((step) => !step.isCompleted)
      .fold<int>(0, (sum, step) => sum + step.estimatedMinutes);

  RecoveryCase copyWith({
    String? id,
    String? platformId,
    String? platformName,
    PlatformCategory? category,
    String? accountLabel,
    String? maskedHint,
    LockReason? lockReason,
    CaseStatus? status,
    CaseUrgency? urgency,
    List<String>? availableMethods,
    List<RecoveryStep>? steps,
    List<RecoveryNote>? notes,
    String? appealDraft,
    String? officialDomain,
    String? officialUrl,
    String? typicalWaitTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RecoveryCase(
      id: id ?? this.id,
      platformId: platformId ?? this.platformId,
      platformName: platformName ?? this.platformName,
      category: category ?? this.category,
      accountLabel: accountLabel ?? this.accountLabel,
      maskedHint: maskedHint ?? this.maskedHint,
      lockReason: lockReason ?? this.lockReason,
      status: status ?? this.status,
      urgency: urgency ?? this.urgency,
      availableMethods: availableMethods ?? this.availableMethods,
      steps: steps ?? this.steps,
      notes: notes ?? this.notes,
      appealDraft: appealDraft ?? this.appealDraft,
      officialDomain: officialDomain ?? this.officialDomain,
      officialUrl: officialUrl ?? this.officialUrl,
      typicalWaitTime: typicalWaitTime ?? this.typicalWaitTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'platformId': platformId,
      'platformName': platformName,
      'category': category.name,
      'accountLabel': accountLabel,
      'maskedHint': maskedHint,
      'lockReason': lockReason.name,
      'status': status.name,
      'urgency': urgency.name,
      'availableMethods': availableMethods,
      'steps': steps.map((step) => step.toJson()).toList(),
      'notes': notes.map((note) => note.toJson()).toList(),
      'appealDraft': appealDraft,
      'officialDomain': officialDomain,
      'officialUrl': officialUrl,
      'typicalWaitTime': typicalWaitTime,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory RecoveryCase.fromJson(Map<String, dynamic> json) {
    final createdRaw = json['createdAt'] as String?;
    final updatedRaw = json['updatedAt'] as String?;
    final rawMethods = json['availableMethods'] as List<dynamic>? ?? const <dynamic>[];
    final rawSteps = json['steps'] as List<dynamic>? ?? const <dynamic>[];
    final rawNotes = json['notes'] as List<dynamic>? ?? const <dynamic>[];

    return RecoveryCase(
      id: json['id'] as String? ?? '',
      platformId: json['platformId'] as String? ?? 'custom',
      platformName: json['platformName'] as String? ?? 'Account',
      category: PlatformCategory.fromName(json['category'] as String?),
      accountLabel: json['accountLabel'] as String? ?? 'Primary account',
      maskedHint: json['maskedHint'] as String? ?? '',
      lockReason: LockReason.fromName(json['lockReason'] as String?),
      status: CaseStatus.fromName(json['status'] as String?),
      urgency: CaseUrgency.fromName(json['urgency'] as String?),
      availableMethods: rawMethods.map((item) => item.toString()).toList(),
      steps: rawSteps
          .whereType<Map<String, dynamic>>()
          .map(RecoveryStep.fromJson)
          .toList(),
      notes: rawNotes
          .whereType<Map<String, dynamic>>()
          .map(RecoveryNote.fromJson)
          .toList(),
      appealDraft: json['appealDraft'] as String? ?? '',
      officialDomain: json['officialDomain'] as String? ?? '',
      officialUrl: json['officialUrl'] as String? ?? '',
      typicalWaitTime: json['typicalWaitTime'] as String? ?? '24-72 hours',
      createdAt: createdRaw != null ? (DateTime.tryParse(createdRaw) ?? DateTime.now()) : DateTime.now(),
      updatedAt: updatedRaw != null ? (DateTime.tryParse(updatedRaw) ?? DateTime.now()) : DateTime.now(),
    );
  }
}

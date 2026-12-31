class RecoveryStep {
  const RecoveryStep({
    required this.id,
    required this.title,
    required this.description,
    required this.tip,
    required this.estimatedMinutes,
    this.isCompleted = false,
    this.isCritical = false,
    this.matchReason = '',
  });

  final String id;
  final String title;
  final String description;
  final String tip;
  final int estimatedMinutes;
  final bool isCompleted;
  final bool isCritical;
  final String matchReason;

  RecoveryStep copyWith({
    String? id,
    String? title,
    String? description,
    String? tip,
    int? estimatedMinutes,
    bool? isCompleted,
    bool? isCritical,
    String? matchReason,
  }) {
    return RecoveryStep(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      tip: tip ?? this.tip,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      isCritical: isCritical ?? this.isCritical,
      matchReason: matchReason ?? this.matchReason,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'tip': tip,
      'estimatedMinutes': estimatedMinutes,
      'isCompleted': isCompleted,
      'isCritical': isCritical,
      'matchReason': matchReason,
    };
  }

  factory RecoveryStep.fromJson(Map<String, dynamic> json) {
    return RecoveryStep(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Recovery step',
      description: json['description'] as String? ?? '',
      tip: json['tip'] as String? ?? '',
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 5,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isCritical: json['isCritical'] as bool? ?? false,
      matchReason: json['matchReason'] as String? ?? '',
    );
  }
}

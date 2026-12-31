class RecoveryStep {
  const RecoveryStep({
    required this.id,
    required this.title,
    required this.description,
    required this.tip,
    required this.estimatedMinutes,
    this.isCompleted = false,
    this.isCritical = false,
  });

  final String id;
  final String title;
  final String description;
  final String tip;
  final int estimatedMinutes;
  final bool isCompleted;
  final bool isCritical;

  RecoveryStep copyWith({
    String? id,
    String? title,
    String? description,
    String? tip,
    int? estimatedMinutes,
    bool? isCompleted,
    bool? isCritical,
  }) {
    return RecoveryStep(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      tip: tip ?? this.tip,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      isCritical: isCritical ?? this.isCritical,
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
    );
  }
}

class RecoveryNote {
  const RecoveryNote({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory RecoveryNote.fromJson(Map<String, dynamic> json) {
    final rawDate = json['createdAt'] as String?;
    return RecoveryNote(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      createdAt: rawDate != null ? (DateTime.tryParse(rawDate) ?? DateTime.now()) : DateTime.now(),
    );
  }
}

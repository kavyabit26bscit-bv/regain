class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordSalt,
    required this.passwordHash,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String passwordSalt;
  final String passwordHash;
  final DateTime createdAt;

  UserAccount copyWith({
    String? fullName,
    String? passwordSalt,
    String? passwordHash,
  }) {
    return UserAccount(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'email': email,
      'passwordSalt': passwordSalt,
      'passwordHash': passwordHash,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    final rawDate = json['createdAt'] as String?;
    return UserAccount(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? 'RegainID User',
      email: json['email'] as String? ?? '',
      passwordSalt: json['passwordSalt'] as String? ?? '',
      passwordHash: json['passwordHash'] as String? ?? '',
      createdAt: rawDate != null
          ? (DateTime.tryParse(rawDate) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

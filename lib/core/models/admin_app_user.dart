class AdminAppUser {
  final String id;
  final String email;
  final String? displayName;
  final String? photoURL;
  final String role; // 'parent', 'educator', 'professional', 'admin'
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? additionalInfo;

  // Getter para obtener el nombre del usuario
  String get name => displayName ?? email.split('@').first;

  AdminAppUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoURL,
    required this.role,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.additionalInfo,
  });

  factory AdminAppUser.fromFirestore(Map<String, dynamic> data, String id) {
    return AdminAppUser(
      id: id,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      photoURL: data['photoURL'],
      role: data['role'] ?? 'parent',
      isActive: data['isActive'] ?? true,
      createdAt: data['createdAt']?.toDate(),
      updatedAt: data['updatedAt']?.toDate(),
      additionalInfo: data['additionalInfo'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'role': role,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'additionalInfo': additionalInfo,
    };
  }

  String get roleDisplayName {
    switch (role) {
      case 'parent':
        return 'Padre/Madre';
      case 'educator':
        return 'Educador/Profesor';
      case 'professional':
        return 'Profesional';
      case 'admin':
        return 'Administrador';
      default:
        return 'Usuario';
    }
  }

  AdminAppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoURL,
    String? role,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? additionalInfo,
  }) {
    return AdminAppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }
}

class AdminRoleRequest {
  final String id;
  final String userId;
  final String userEmail;
  final String? userName;
  final String currentRole;
  final String requestedRole;
  final String status; // 'pending', 'approved', 'rejected'
  final String? reason;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final String? approvedBy;
  final String? rejectedBy;
  final String? rejectionReason;

  AdminRoleRequest({
    required this.id,
    required this.userId,
    required this.userEmail,
    this.userName,
    required this.currentRole,
    required this.requestedRole,
    required this.status,
    this.reason,
    required this.createdAt,
    this.approvedAt,
    this.rejectedAt,
    this.approvedBy,
    this.rejectedBy,
    this.rejectionReason,
  });

  factory AdminRoleRequest.fromFirestore(Map<String, dynamic> data, String id) {
    return AdminRoleRequest(
      id: id,
      userId: data['userId'] ?? '',
      userEmail: data['userEmail'] ?? '',
      userName: data['userName'],
      currentRole: data['currentRole'] ?? '',
      requestedRole: data['requestedRole'] ?? '',
      status: data['status'] ?? 'pending',
      reason: data['reason'],
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
      approvedAt: data['approvedAt']?.toDate(),
      rejectedAt: data['rejectedAt']?.toDate(),
      approvedBy: data['approvedBy'],
      rejectedBy: data['rejectedBy'],
      rejectionReason: data['rejectionReason'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'userName': userName,
      'currentRole': currentRole,
      'requestedRole': requestedRole,
      'status': status,
      'reason': reason,
      'createdAt': createdAt,
      'approvedAt': approvedAt,
      'rejectedAt': rejectedAt,
      'approvedBy': approvedBy,
      'rejectedBy': rejectedBy,
      'rejectionReason': rejectionReason,
    };
  }

  String get currentRoleDisplayName {
    switch (currentRole) {
      case 'parent':
        return 'Padre/Educador';
      case 'professional':
        return 'Profesional';
      case 'admin':
        return 'Administrador';
      default:
        return 'Usuario';
    }
  }

  String get requestedRoleDisplayName {
    switch (requestedRole) {
      case 'parent':
        return 'Padre/Educador';
      case 'professional':
        return 'Profesional';
      case 'admin':
        return 'Administrador';
      default:
        return 'Usuario';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case 'pending':
        return 'Pendiente';
      case 'approved':
        return 'Aprobada';
      case 'rejected':
        return 'Rechazada';
      default:
        return 'Desconocido';
    }
  }
}

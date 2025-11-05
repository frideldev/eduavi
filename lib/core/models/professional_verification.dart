import 'package:cloud_firestore/cloud_firestore.dart';

enum VerificationStatus {
  pending('pending', 'Pendiente', '🟡'),
  inReview('in_review', 'En Revisión', '🔍'),
  approved('approved', 'Aprobado', '✅'),
  rejected('rejected', 'Rechazado', '❌'),
  suspended('suspended', 'Suspendido', '⏸️');

  const VerificationStatus(this.value, this.displayName, this.icon);

  final String value;
  final String displayName;
  final String icon;

  static VerificationStatus fromString(String value) {
    return VerificationStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => VerificationStatus.pending,
    );
  }
}

class ProfessionalVerification {
  final String id;
  final String professionalId;
  final String userId;
  final VerificationStatus status;
  final String? reviewerId;
  final String? reviewerName;
  final String? reviewNotes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? reviewedAt;
  final List<String> documentsUploaded;
  final Map<String, dynamic> verificationData;
  final int reviewAttempts;

  ProfessionalVerification({
    required this.id,
    required this.professionalId,
    required this.userId,
    required this.status,
    this.reviewerId,
    this.reviewerName,
    this.reviewNotes,
    required this.createdAt,
    required this.updatedAt,
    this.reviewedAt,
    this.documentsUploaded = const [],
    this.verificationData = const {},
    this.reviewAttempts = 0,
  });

  factory ProfessionalVerification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ProfessionalVerification(
      id: doc.id,
      professionalId: data['professionalId'] ?? '',
      userId: data['userId'] ?? '',
      status: VerificationStatus.fromString(data['status'] ?? 'pending'),
      reviewerId: data['reviewerId'],
      reviewerName: data['reviewerName'],
      reviewNotes: data['reviewNotes'],
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
      updatedAt: data['updatedAt']?.toDate() ?? DateTime.now(),
      reviewedAt: data['reviewedAt']?.toDate(),
      documentsUploaded: List<String>.from(data['documentsUploaded'] ?? []),
      verificationData: data['verificationData'] ?? {},
      reviewAttempts: data['reviewAttempts'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'professionalId': professionalId,
      'userId': userId,
      'status': status.value,
      'reviewerId': reviewerId,
      'reviewerName': reviewerName,
      'reviewNotes': reviewNotes,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'reviewedAt': reviewedAt,
      'documentsUploaded': documentsUploaded,
      'verificationData': verificationData,
      'reviewAttempts': reviewAttempts,
    };
  }

  ProfessionalVerification copyWith({
    VerificationStatus? status,
    String? reviewerId,
    String? reviewerName,
    String? reviewNotes,
    DateTime? updatedAt,
    DateTime? reviewedAt,
    List<String>? documentsUploaded,
    Map<String, dynamic>? verificationData,
    int? reviewAttempts,
  }) {
    return ProfessionalVerification(
      id: id,
      professionalId: professionalId,
      userId: userId,
      status: status ?? this.status,
      reviewerId: reviewerId ?? this.reviewerId,
      reviewerName: reviewerName ?? this.reviewerName,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      reviewedAt: reviewedAt ?? this.reviewedAt,
      documentsUploaded: documentsUploaded ?? this.documentsUploaded,
      verificationData: verificationData ?? this.verificationData,
      reviewAttempts: reviewAttempts ?? this.reviewAttempts,
    );
  }

  // Getters útiles
  bool get isPending => status == VerificationStatus.pending;
  bool get isInReview => status == VerificationStatus.inReview;
  bool get isApproved => status == VerificationStatus.approved;
  bool get isRejected => status == VerificationStatus.rejected;
  bool get isSuspended => status == VerificationStatus.suspended;

  String get statusDisplay => '${status.icon} ${status.displayName}';

  Duration get timeSinceCreated => DateTime.now().difference(createdAt);
  Duration? get timeSinceReview =>
      reviewedAt != null ? DateTime.now().difference(reviewedAt!) : null;

  bool get needsAttention => isPending && timeSinceCreated.inDays > 3;
}

class VerificationDocument {
  final String id;
  final String verificationId;
  final String fileName;
  final String fileUrl;
  final String documentType;
  final DateTime uploadedAt;
  final bool isVerified;
  final String? verifierNotes;

  VerificationDocument({
    required this.id,
    required this.verificationId,
    required this.fileName,
    required this.fileUrl,
    required this.documentType,
    required this.uploadedAt,
    this.isVerified = false,
    this.verifierNotes,
  });

  factory VerificationDocument.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return VerificationDocument(
      id: doc.id,
      verificationId: data['verificationId'] ?? '',
      fileName: data['fileName'] ?? '',
      fileUrl: data['fileUrl'] ?? '',
      documentType: data['documentType'] ?? '',
      uploadedAt: data['uploadedAt']?.toDate() ?? DateTime.now(),
      isVerified: data['isVerified'] ?? false,
      verifierNotes: data['verifierNotes'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'verificationId': verificationId,
      'fileName': fileName,
      'fileUrl': fileUrl,
      'documentType': documentType,
      'uploadedAt': uploadedAt,
      'isVerified': isVerified,
      'verifierNotes': verifierNotes,
    };
  }
}

// Tipos de documentos requeridos para verificación
enum DocumentType {
  professionalLicense('professional_license', 'Licencia Profesional'),
  certificate('certificate', 'Certificado de Estudios'),
  identification('identification', 'Documento de Identidad'),
  specialty('specialty', 'Certificado de Especialidad'),
  experience('experience', 'Comprobante de Experiencia'),
  other('other', 'Otro Documento');

  const DocumentType(this.value, this.displayName);

  final String value;
  final String displayName;

  static DocumentType fromString(String value) {
    return DocumentType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => DocumentType.other,
    );
  }
}

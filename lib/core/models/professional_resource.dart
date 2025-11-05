import 'package:cloud_firestore/cloud_firestore.dart';

enum ResourceType {
  evaluationProtocol('evaluation_protocol', 'Protocolo de Evaluación', '📋'),
  interventionPlan('intervention_plan', 'Plan de Intervención', '🎯'),
  therapeuticMaterial('therapeutic_material', 'Material Terapéutico', '🧩'),
  reportTemplate('report_template', 'Plantilla de Informe', '📄'),
  researchPaper('research_paper', 'Investigación', '📚'),
  digitalTool('digital_tool', 'Herramienta Digital', '💻'),
  worksheet('worksheet', 'Hoja de Trabajo', '📝'),
  guide('guide', 'Guía', '📖'),
  checklist('checklist', 'Lista de Verificación', '✅'),
  other('other', 'Otro', '📁');

  const ResourceType(this.value, this.displayName, this.icon);

  final String value;
  final String displayName;
  final String icon;

  static ResourceType fromString(String value) {
    return ResourceType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ResourceType.other,
    );
  }
}

enum ResourceCategory {
  autism('autism', 'Autismo/TEA'),
  adhd('adhd', 'TDAH'),
  speechTherapy('speech_therapy', 'Fonoaudiología'),
  occupationalTherapy('occupational_therapy', 'Terapia Ocupacional'),
  psychology('psychology', 'Psicología'),
  education('education', 'Educación Especial'),
  parentSupport('parent_support', 'Apoyo a Padres'),
  assessment('assessment', 'Evaluación'),
  intervention('intervention', 'Intervención'),
  development('development', 'Desarrollo'),
  behavior('behavior', 'Conducta'),
  communication('communication', 'Comunicación'),
  motor('motor', 'Habilidades Motoras'),
  sensory('sensory', 'Integración Sensorial'),
  social('social', 'Habilidades Sociales'),
  cognitive('cognitive', 'Habilidades Cognitivas'),
  other('other', 'Otro');

  const ResourceCategory(this.value, this.displayName);

  final String value;
  final String displayName;

  static ResourceCategory fromString(String value) {
    return ResourceCategory.values.firstWhere(
      (category) => category.value == value,
      orElse: () => ResourceCategory.other,
    );
  }
}

enum ResourceStatus {
  draft('draft', 'Borrador', '📝'),
  pendingReview('pending_review', 'Pendiente de Revisión', '⏳'),
  approved('approved', 'Aprobado', '✅'),
  rejected('rejected', 'Rechazado', '❌'),
  archived('archived', 'Archivado', '📦');

  const ResourceStatus(this.value, this.displayName, this.icon);

  final String value;
  final String displayName;
  final String icon;

  static ResourceStatus fromString(String value) {
    return ResourceStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => ResourceStatus.draft,
    );
  }
}

class ProfessionalResource {
  final String id;
  final String authorId;
  final String authorName;
  final String authorProfession;
  final String title;
  final String description;
  final String shortDescription;
  final ResourceType type;
  final ResourceCategory category;
  final List<String> tags;
  final ResourceStatus status;
  final List<String> fileUrls;
  final List<String> imageUrls;
  final String thumbnailUrl;
  final Map<String, dynamic> metadata;
  final List<String> targetAges; // Ej: ['3-5 años', '6-12 años']
  final String difficulty; // 'Básico', 'Intermedio', 'Avanzado'
  final String language;
  final bool isFree;
  final double rating;
  final int totalReviews;
  final int downloadCount;
  final int viewCount;
  final List<ResourceReview> reviews;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? publishedAt;
  final String? reviewNotes;
  final bool isFeatured;
  final Map<String, dynamic> analytics;

  ProfessionalResource({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorProfession,
    required this.title,
    required this.description,
    required this.shortDescription,
    required this.type,
    required this.category,
    this.tags = const [],
    required this.status,
    this.fileUrls = const [],
    this.imageUrls = const [],
    this.thumbnailUrl = '',
    this.metadata = const {},
    this.targetAges = const [],
    this.difficulty = 'Básico',
    this.language = 'Español',
    this.isFree = true,
    this.rating = 0.0,
    this.totalReviews = 0,
    this.downloadCount = 0,
    this.viewCount = 0,
    this.reviews = const [],
    required this.createdAt,
    required this.updatedAt,
    this.publishedAt,
    this.reviewNotes,
    this.isFeatured = false,
    this.analytics = const {},
  });

  // Getters útiles
  bool get isPublished => status == ResourceStatus.approved;
  bool get hasFiles => fileUrls.isNotEmpty;
  bool get hasImages => imageUrls.isNotEmpty;
  String get formattedRating =>
      rating > 0 ? '${rating.toStringAsFixed(1)} ⭐' : 'Sin valoraciones';
  String get formattedDownloads => downloadCount > 1000
      ? '${(downloadCount / 1000).toStringAsFixed(1)}k descargas'
      : '$downloadCount descargas';

  String get difficultyIcon {
    switch (difficulty) {
      case 'Básico':
        return '🟢';
      case 'Intermedio':
        return '🟡';
      case 'Avanzado':
        return '🔴';
      default:
        return '⚪';
    }
  }

  // Conversión desde Firestore
  factory ProfessionalResource.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ProfessionalResource(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? '',
      authorProfession: data['authorProfession'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      shortDescription: data['shortDescription'] ?? '',
      type: ResourceType.fromString(data['type'] ?? 'other'),
      category: ResourceCategory.fromString(data['category'] ?? 'other'),
      tags: List<String>.from(data['tags'] ?? []),
      status: ResourceStatus.fromString(data['status'] ?? 'draft'),
      fileUrls: List<String>.from(data['fileUrls'] ?? []),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      thumbnailUrl: data['thumbnailUrl'] ?? '',
      metadata: data['metadata'] ?? {},
      targetAges: List<String>.from(data['targetAges'] ?? []),
      difficulty: data['difficulty'] ?? 'Básico',
      language: data['language'] ?? 'Español',
      isFree: data['isFree'] ?? true,
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalReviews: data['totalReviews'] ?? 0,
      downloadCount: data['downloadCount'] ?? 0,
      viewCount: data['viewCount'] ?? 0,
      reviews: (data['reviews'] as List<dynamic>?)
              ?.map((review) => ResourceReview.fromMap(review))
              .toList() ??
          [],
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
      updatedAt: data['updatedAt']?.toDate() ?? DateTime.now(),
      publishedAt: data['publishedAt']?.toDate(),
      reviewNotes: data['reviewNotes'],
      isFeatured: data['isFeatured'] ?? false,
      analytics: data['analytics'] ?? {},
    );
  }

  // Conversión a Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorProfession': authorProfession,
      'title': title,
      'description': description,
      'shortDescription': shortDescription,
      'type': type.value,
      'category': category.value,
      'tags': tags,
      'status': status.value,
      'fileUrls': fileUrls,
      'imageUrls': imageUrls,
      'thumbnailUrl': thumbnailUrl,
      'metadata': metadata,
      'targetAges': targetAges,
      'difficulty': difficulty,
      'language': language,
      'isFree': isFree,
      'rating': rating,
      'totalReviews': totalReviews,
      'downloadCount': downloadCount,
      'viewCount': viewCount,
      'reviews': reviews.map((review) => review.toMap()).toList(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'publishedAt': publishedAt,
      'reviewNotes': reviewNotes,
      'isFeatured': isFeatured,
      'analytics': analytics,
    };
  }

  // Método copyWith
  ProfessionalResource copyWith({
    String? authorName,
    String? authorProfession,
    String? title,
    String? description,
    String? shortDescription,
    ResourceType? type,
    ResourceCategory? category,
    List<String>? tags,
    ResourceStatus? status,
    List<String>? fileUrls,
    List<String>? imageUrls,
    String? thumbnailUrl,
    Map<String, dynamic>? metadata,
    List<String>? targetAges,
    String? difficulty,
    String? language,
    bool? isFree,
    double? rating,
    int? totalReviews,
    int? downloadCount,
    int? viewCount,
    List<ResourceReview>? reviews,
    DateTime? updatedAt,
    DateTime? publishedAt,
    String? reviewNotes,
    bool? isFeatured,
    Map<String, dynamic>? analytics,
  }) {
    return ProfessionalResource(
      id: id,
      authorId: authorId,
      authorName: authorName ?? this.authorName,
      authorProfession: authorProfession ?? this.authorProfession,
      title: title ?? this.title,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      type: type ?? this.type,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      status: status ?? this.status,
      fileUrls: fileUrls ?? this.fileUrls,
      imageUrls: imageUrls ?? this.imageUrls,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      metadata: metadata ?? this.metadata,
      targetAges: targetAges ?? this.targetAges,
      difficulty: difficulty ?? this.difficulty,
      language: language ?? this.language,
      isFree: isFree ?? this.isFree,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      downloadCount: downloadCount ?? this.downloadCount,
      viewCount: viewCount ?? this.viewCount,
      reviews: reviews ?? this.reviews,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      publishedAt: publishedAt ?? this.publishedAt,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      isFeatured: isFeatured ?? this.isFeatured,
      analytics: analytics ?? this.analytics,
    );
  }
}

class ResourceReview {
  final String id;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final bool isVerified;
  final bool isHelpful;
  final int helpfulCount;

  ResourceReview({
    required this.id,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isVerified = false,
    this.isHelpful = false,
    this.helpfulCount = 0,
  });

  factory ResourceReview.fromMap(Map<String, dynamic> map) {
    return ResourceReview(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      comment: map['comment'] ?? '',
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
      isVerified: map['isVerified'] ?? false,
      isHelpful: map['isHelpful'] ?? false,
      helpfulCount: map['helpfulCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
      'isVerified': isVerified,
      'isHelpful': isHelpful,
      'helpfulCount': helpfulCount,
    };
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

enum WorkshopStatus {
  draft('draft', 'Borrador', '📝'),
  published('published', 'Publicado', '✅'),
  inProgress('in_progress', 'En Progreso', '🔄'),
  completed('completed', 'Completado', '🏁'),
  cancelled('cancelled', 'Cancelado', '❌');

  const WorkshopStatus(this.value, this.displayName, this.icon);

  final String value;
  final String displayName;
  final String icon;

  static WorkshopStatus fromString(String value) {
    return WorkshopStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => WorkshopStatus.draft,
    );
  }
}

enum WorkshopCategory {
  autism('autism', 'Autismo'),
  adhd('adhd', 'TDAH'),
  speechTherapy('speech_therapy', 'Fonoaudiología'),
  occupationalTherapy('occupational_therapy', 'Terapia Ocupacional'),
  psychology('psychology', 'Psicología'),
  education('education', 'Educación'),
  parentTraining('parent_training', 'Formación para Padres'),
  professional('professional', 'Desarrollo Profesional'),
  other('other', 'Otro');

  const WorkshopCategory(this.value, this.displayName);

  final String value;
  final String displayName;

  static WorkshopCategory fromString(String value) {
    return WorkshopCategory.values.firstWhere(
      (category) => category.value == value,
      orElse: () => WorkshopCategory.other,
    );
  }
}

class Workshop {
  final String id;
  final String facilitatorId;
  final String facilitatorName;
  final String facilitatorProfession;
  final String title;
  final String description;
  final String shortDescription;
  final WorkshopCategory category;
  final List<String> tags;
  final WorkshopStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final int durationHours;
  final int maxParticipants;
  final int currentParticipants;
  final double price;
  final String currency;
  final bool isFree;
  final String imageUrl;
  final List<String> galleryImages;
  final Map<String, dynamic> requirements;
  final List<String> learningObjectives;
  final List<String> topics;
  final String meetingLink;
  final String meetingPassword;
  final Map<String, dynamic> materials;
  final double rating;
  final int totalReviews;
  final List<WorkshopReview> reviews;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isRecurring;
  final Map<String, dynamic> recurringSettings;
  final List<String> participantIds;
  final Map<String, dynamic> analytics;

  Workshop({
    required this.id,
    required this.facilitatorId,
    required this.facilitatorName,
    required this.facilitatorProfession,
    required this.title,
    required this.description,
    required this.shortDescription,
    required this.category,
    this.tags = const [],
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.durationHours,
    required this.maxParticipants,
    this.currentParticipants = 0,
    required this.price,
    this.currency = 'BOB',
    this.isFree = false,
    this.imageUrl = '',
    this.galleryImages = const [],
    this.requirements = const {},
    this.learningObjectives = const [],
    this.topics = const [],
    this.meetingLink = '',
    this.meetingPassword = '',
    this.materials = const {},
    this.rating = 0.0,
    this.totalReviews = 0,
    this.reviews = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isRecurring = false,
    this.recurringSettings = const {},
    this.participantIds = const [],
    this.analytics = const {},
  });

  // Getters útiles
  bool get hasAvailableSpots => currentParticipants < maxParticipants;
  int get availableSpots => maxParticipants - currentParticipants;
  bool get isUpcoming => startDate.isAfter(DateTime.now());
  bool get isActive => status == WorkshopStatus.inProgress;
  bool get isCompleted => status == WorkshopStatus.completed;
  bool get canEnroll =>
      hasAvailableSpots && isUpcoming && status == WorkshopStatus.published;

  String get formattedPrice => isFree ? 'Gratis' : '$price $currency';
  String get formattedDuration =>
      durationHours == 1 ? '1 hora' : '$durationHours horas';
  String get enrollmentStatus =>
      '$currentParticipants/$maxParticipants inscritos';

  String get ratingText => rating > 0
      ? '${rating.toStringAsFixed(1)} ⭐ ($totalReviews reseñas)'
      : 'Sin reseñas';

  // Conversión desde Firestore
  factory Workshop.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Workshop(
      id: doc.id,
      facilitatorId: data['facilitatorId'] ?? '',
      facilitatorName: data['facilitatorName'] ?? '',
      facilitatorProfession: data['facilitatorProfession'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      shortDescription: data['shortDescription'] ?? '',
      category: WorkshopCategory.fromString(data['category'] ?? 'other'),
      tags: List<String>.from(data['tags'] ?? []),
      status: WorkshopStatus.fromString(data['status'] ?? 'draft'),
      startDate: data['startDate']?.toDate() ?? DateTime.now(),
      endDate: data['endDate']?.toDate() ?? DateTime.now(),
      durationHours: data['durationHours'] ?? 1,
      maxParticipants: data['maxParticipants'] ?? 10,
      currentParticipants: data['currentParticipants'] ?? 0,
      price: (data['price'] ?? 0.0).toDouble(),
      currency: data['currency'] ?? 'BOB',
      isFree: data['isFree'] ?? false,
      imageUrl: data['imageUrl'] ?? '',
      galleryImages: List<String>.from(data['galleryImages'] ?? []),
      requirements: data['requirements'] ?? {},
      learningObjectives: List<String>.from(data['learningObjectives'] ?? []),
      topics: List<String>.from(data['topics'] ?? []),
      meetingLink: data['meetingLink'] ?? '',
      meetingPassword: data['meetingPassword'] ?? '',
      materials: data['materials'] ?? {},
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalReviews: data['totalReviews'] ?? 0,
      reviews: (data['reviews'] as List<dynamic>?)
              ?.map((review) => WorkshopReview.fromMap(review))
              .toList() ??
          [],
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
      updatedAt: data['updatedAt']?.toDate() ?? DateTime.now(),
      isRecurring: data['isRecurring'] ?? false,
      recurringSettings: data['recurringSettings'] ?? {},
      participantIds: List<String>.from(data['participantIds'] ?? []),
      analytics: data['analytics'] ?? {},
    );
  }

  // Conversión a Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'facilitatorId': facilitatorId,
      'facilitatorName': facilitatorName,
      'facilitatorProfession': facilitatorProfession,
      'title': title,
      'description': description,
      'shortDescription': shortDescription,
      'category': category.value,
      'tags': tags,
      'status': status.value,
      'startDate': startDate,
      'endDate': endDate,
      'durationHours': durationHours,
      'maxParticipants': maxParticipants,
      'currentParticipants': currentParticipants,
      'price': price,
      'currency': currency,
      'isFree': isFree,
      'imageUrl': imageUrl,
      'galleryImages': galleryImages,
      'requirements': requirements,
      'learningObjectives': learningObjectives,
      'topics': topics,
      'meetingLink': meetingLink,
      'meetingPassword': meetingPassword,
      'materials': materials,
      'rating': rating,
      'totalReviews': totalReviews,
      'reviews': reviews.map((review) => review.toMap()).toList(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isRecurring': isRecurring,
      'recurringSettings': recurringSettings,
      'participantIds': participantIds,
      'analytics': analytics,
    };
  }

  // Método copyWith
  Workshop copyWith({
    String? facilitatorName,
    String? facilitatorProfession,
    String? title,
    String? description,
    String? shortDescription,
    WorkshopCategory? category,
    List<String>? tags,
    WorkshopStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    int? durationHours,
    int? maxParticipants,
    int? currentParticipants,
    double? price,
    String? currency,
    bool? isFree,
    String? imageUrl,
    List<String>? galleryImages,
    Map<String, dynamic>? requirements,
    List<String>? learningObjectives,
    List<String>? topics,
    String? meetingLink,
    String? meetingPassword,
    Map<String, dynamic>? materials,
    double? rating,
    int? totalReviews,
    List<WorkshopReview>? reviews,
    DateTime? updatedAt,
    bool? isRecurring,
    Map<String, dynamic>? recurringSettings,
    List<String>? participantIds,
    Map<String, dynamic>? analytics,
  }) {
    return Workshop(
      id: id,
      facilitatorId: facilitatorId,
      facilitatorName: facilitatorName ?? this.facilitatorName,
      facilitatorProfession:
          facilitatorProfession ?? this.facilitatorProfession,
      title: title ?? this.title,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      durationHours: durationHours ?? this.durationHours,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      currentParticipants: currentParticipants ?? this.currentParticipants,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      isFree: isFree ?? this.isFree,
      imageUrl: imageUrl ?? this.imageUrl,
      galleryImages: galleryImages ?? this.galleryImages,
      requirements: requirements ?? this.requirements,
      learningObjectives: learningObjectives ?? this.learningObjectives,
      topics: topics ?? this.topics,
      meetingLink: meetingLink ?? this.meetingLink,
      meetingPassword: meetingPassword ?? this.meetingPassword,
      materials: materials ?? this.materials,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      reviews: reviews ?? this.reviews,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isRecurring: isRecurring ?? this.isRecurring,
      recurringSettings: recurringSettings ?? this.recurringSettings,
      participantIds: participantIds ?? this.participantIds,
      analytics: analytics ?? this.analytics,
    );
  }
}

class WorkshopReview {
  final String id;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final bool isVerified;

  WorkshopReview({
    required this.id,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isVerified = false,
  });

  factory WorkshopReview.fromMap(Map<String, dynamic> map) {
    return WorkshopReview(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      comment: map['comment'] ?? '',
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
      isVerified: map['isVerified'] ?? false,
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
    };
  }
}

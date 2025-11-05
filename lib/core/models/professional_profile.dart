import 'package:cloud_firestore/cloud_firestore.dart';

class ProfessionalProfile {
  final String id;
  final String userId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String profession;
  final String specialization;
  final String description;
  final String education;
  final List<String> certifications;
  final List<String> languages;
  final int yearsOfExperience;
  final String licenseNumber;
  final String clinicOrInstitution;
  final String address;
  final String city;
  final String state;
  final List<String> servicesOffered;
  final Map<String, dynamic> availability; // Horarios disponibles
  final double rating;
  final int totalReviews;
  final List<ProfessionalReview> reviews;
  final Map<String, dynamic> pricing; // Precios de consultas
  final bool isVerified;
  final bool isActive;
  final DateTime? verifiedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? profileImageUrl;
  final List<String> galleryImages;
  final Map<String, dynamic> socialLinks;

  ProfessionalProfile({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.profession,
    required this.specialization,
    required this.description,
    required this.education,
    required this.certifications,
    required this.languages,
    required this.yearsOfExperience,
    required this.licenseNumber,
    required this.clinicOrInstitution,
    required this.address,
    required this.city,
    required this.state,
    required this.servicesOffered,
    required this.availability,
    this.rating = 0.0,
    this.totalReviews = 0,
    this.reviews = const [],
    required this.pricing,
    this.isVerified = false,
    this.isActive = true,
    this.verifiedAt,
    required this.createdAt,
    required this.updatedAt,
    this.profileImageUrl,
    this.galleryImages = const [],
    this.socialLinks = const {},
  });

  // Getters útiles
  String get fullName => '$firstName $lastName';

  String get experienceText => yearsOfExperience == 1
      ? '1 año de experiencia'
      : '$yearsOfExperience años de experiencia';

  String get ratingText => rating > 0
      ? '${rating.toStringAsFixed(1)} ⭐ ($totalReviews reseñas)'
      : 'Sin reseñas aún';

  bool get hasProfileImage =>
      profileImageUrl != null && profileImageUrl!.isNotEmpty;

  // Conversión desde Firestore
  factory ProfessionalProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ProfessionalProfile(
      id: doc.id,
      userId: data['userId'] ?? '',
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      profession: data['profession'] ?? '',
      specialization: data['specialization'] ?? '',
      description: data['description'] ?? '',
      education: data['education'] ?? '',
      certifications: List<String>.from(data['certifications'] ?? []),
      languages: List<String>.from(data['languages'] ?? []),
      yearsOfExperience: data['yearsOfExperience'] ?? 0,
      licenseNumber: data['licenseNumber'] ?? '',
      clinicOrInstitution: data['clinicOrInstitution'] ?? '',
      address: data['address'] ?? '',
      city: data['city'] ?? '',
      state: data['state'] ?? '',
      servicesOffered: List<String>.from(data['servicesOffered'] ?? []),
      availability: data['availability'] ?? {},
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalReviews: data['totalReviews'] ?? 0,
      reviews: (data['reviews'] as List<dynamic>?)
              ?.map((review) => ProfessionalReview.fromMap(review))
              .toList() ??
          [],
      pricing: data['pricing'] ?? {},
      isVerified: data['isVerified'] ?? false,
      isActive: data['isActive'] ?? true,
      verifiedAt: data['verifiedAt']?.toDate(),
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
      updatedAt: data['updatedAt']?.toDate() ?? DateTime.now(),
      profileImageUrl: data['profileImageUrl'],
      galleryImages: List<String>.from(data['galleryImages'] ?? []),
      socialLinks: data['socialLinks'] ?? {},
    );
  }

  // Conversión a Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'profession': profession,
      'specialization': specialization,
      'description': description,
      'education': education,
      'certifications': certifications,
      'languages': languages,
      'yearsOfExperience': yearsOfExperience,
      'licenseNumber': licenseNumber,
      'clinicOrInstitution': clinicOrInstitution,
      'address': address,
      'city': city,
      'state': state,
      'servicesOffered': servicesOffered,
      'availability': availability,
      'rating': rating,
      'totalReviews': totalReviews,
      'reviews': reviews.map((review) => review.toMap()).toList(),
      'pricing': pricing,
      'isVerified': isVerified,
      'isActive': isActive,
      'verifiedAt': verifiedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'profileImageUrl': profileImageUrl,
      'galleryImages': galleryImages,
      'socialLinks': socialLinks,
    };
  }

  // Método copyWith
  ProfessionalProfile copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? profession,
    String? specialization,
    String? description,
    String? education,
    List<String>? certifications,
    List<String>? languages,
    int? yearsOfExperience,
    String? licenseNumber,
    String? clinicOrInstitution,
    String? address,
    String? city,
    String? state,
    List<String>? servicesOffered,
    Map<String, dynamic>? availability,
    double? rating,
    int? totalReviews,
    List<ProfessionalReview>? reviews,
    Map<String, dynamic>? pricing,
    bool? isVerified,
    bool? isActive,
    DateTime? verifiedAt,
    DateTime? updatedAt,
    String? profileImageUrl,
    List<String>? galleryImages,
    Map<String, dynamic>? socialLinks,
  }) {
    return ProfessionalProfile(
      id: id,
      userId: userId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profession: profession ?? this.profession,
      specialization: specialization ?? this.specialization,
      description: description ?? this.description,
      education: education ?? this.education,
      certifications: certifications ?? this.certifications,
      languages: languages ?? this.languages,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      clinicOrInstitution: clinicOrInstitution ?? this.clinicOrInstitution,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      servicesOffered: servicesOffered ?? this.servicesOffered,
      availability: availability ?? this.availability,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      reviews: reviews ?? this.reviews,
      pricing: pricing ?? this.pricing,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      galleryImages: galleryImages ?? this.galleryImages,
      socialLinks: socialLinks ?? this.socialLinks,
    );
  }
}

class ProfessionalReview {
  final String id;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final bool isVerified;

  ProfessionalReview({
    required this.id,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isVerified = false,
  });

  factory ProfessionalReview.fromMap(Map<String, dynamic> map) {
    return ProfessionalReview(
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

// Enums para mejor tipado
enum ProfessionType {
  psychologist,
  occupationalTherapist,
  speechTherapist,
  physicalTherapist,
  behaviorAnalyst,
  pediatrician,
  neurologist,
  psychiatrist,
  educator,
  other,
}

enum SpecializationType {
  autism,
  adhd,
  learningDisabilities,
  speechDelay,
  motorSkills,
  sensoryIntegration,
  behaviorAnalysis,
  neurodevelopment,
  earlyIntervention,
  other,
}

extension ProfessionTypeExtension on ProfessionType {
  String get displayName {
    switch (this) {
      case ProfessionType.psychologist:
        return 'Psicólogo/a';
      case ProfessionType.occupationalTherapist:
        return 'Terapeuta Ocupacional';
      case ProfessionType.speechTherapist:
        return 'Fonoaudiólogo/a';
      case ProfessionType.physicalTherapist:
        return 'Fisioterapeuta';
      case ProfessionType.behaviorAnalyst:
        return 'Analista de Conducta';
      case ProfessionType.pediatrician:
        return 'Pediatra';
      case ProfessionType.neurologist:
        return 'Neurólogo/a';
      case ProfessionType.psychiatrist:
        return 'Psiquiatra';
      case ProfessionType.educator:
        return 'Educador/a Especial';
      case ProfessionType.other:
        return 'Otro';
    }
  }
}

extension SpecializationTypeExtension on SpecializationType {
  String get displayName {
    switch (this) {
      case SpecializationType.autism:
        return 'Trastornos del Espectro Autista';
      case SpecializationType.adhd:
        return 'TDAH';
      case SpecializationType.learningDisabilities:
        return 'Dificultades de Aprendizaje';
      case SpecializationType.speechDelay:
        return 'Retraso del Lenguaje';
      case SpecializationType.motorSkills:
        return 'Habilidades Motoras';
      case SpecializationType.sensoryIntegration:
        return 'Integración Sensorial';
      case SpecializationType.behaviorAnalysis:
        return 'Análisis de Conducta';
      case SpecializationType.neurodevelopment:
        return 'Neurodesarrollo';
      case SpecializationType.earlyIntervention:
        return 'Intervención Temprana';
      case SpecializationType.other:
        return 'Otra especialización';
    }
  }
}

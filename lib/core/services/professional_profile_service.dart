import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/professional_profile.dart';

class ProfessionalProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Referencia a la colección de perfiles profesionales
  CollectionReference get _profilesCollection =>
      _firestore.collection('professional_profiles');

  // Crear perfil profesional
  Future<String> createProfessionalProfile(ProfessionalProfile profile) async {
    try {
      final docRef = await _profilesCollection.add(profile.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Error al crear perfil profesional: $e');
    }
  }

  // Obtener perfil profesional por ID de usuario
  Future<ProfessionalProfile?> getProfessionalProfileByUserId(
      String userId) async {
    try {
      final querySnapshot = await _profilesCollection
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return ProfessionalProfile.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener perfil profesional: $e');
    }
  }

  // Obtener perfil profesional por ID de documento
  Future<ProfessionalProfile?> getProfessionalProfileById(
      String profileId) async {
    try {
      final doc = await _profilesCollection.doc(profileId).get();
      if (doc.exists) {
        return ProfessionalProfile.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener perfil profesional: $e');
    }
  }

  // Actualizar perfil profesional
  Future<void> updateProfessionalProfile(
      String profileId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _profilesCollection.doc(profileId).update(updates);
    } catch (e) {
      throw Exception('Error al actualizar perfil profesional: $e');
    }
  }

  // Verificar perfil profesional
  Future<void> verifyProfessionalProfile(
      String profileId, bool isVerified) async {
    try {
      await _profilesCollection.doc(profileId).update({
        'isVerified': isVerified,
        'verifiedAt': isVerified ? FieldValue.serverTimestamp() : null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error al verificar perfil profesional: $e');
    }
  }

  // Obtener todos los perfiles profesionales (para admin)
  Future<List<ProfessionalProfile>> getAllProfessionalProfiles({
    int? limit,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _profilesCollection.orderBy('createdAt', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => ProfessionalProfile.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener perfiles profesionales: $e');
    }
  }

  // Buscar profesionales por especialización
  Future<List<ProfessionalProfile>> searchProfessionalsBySpecialization(
    String specialization, {
    int? limit,
  }) async {
    try {
      Query query = _profilesCollection
          .where('specialization', isEqualTo: specialization)
          .where('isActive', isEqualTo: true)
          .orderBy('rating', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => ProfessionalProfile.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Error al buscar profesionales: $e');
    }
  }

  // Buscar profesionales por ciudad
  Future<List<ProfessionalProfile>> searchProfessionalsByCity(
    String city, {
    int? limit,
  }) async {
    try {
      Query query = _profilesCollection
          .where('city', isEqualTo: city)
          .where('isActive', isEqualTo: true)
          .orderBy('rating', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => ProfessionalProfile.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Error al buscar profesionales por ciudad: $e');
    }
  }

  // Obtener profesionales mejor calificados
  Future<List<ProfessionalProfile>> getTopRatedProfessionals({
    int limit = 10,
  }) async {
    try {
      final querySnapshot = await _profilesCollection
          .where('isActive', isEqualTo: true)
          .where('isVerified', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(limit)
          .get();

      return querySnapshot.docs
          .map((doc) => ProfessionalProfile.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener profesionales mejor calificados: $e');
    }
  }

  // Agregar reseña a un profesional
  Future<void> addReviewToProfessional(
    String profileId,
    ProfessionalReview review,
  ) async {
    try {
      final batch = _firestore.batch();
      final profileRef = _profilesCollection.doc(profileId);

      // Obtener el perfil actual
      final profileDoc = await profileRef.get();
      if (!profileDoc.exists) {
        throw Exception('Perfil profesional no encontrado');
      }

      final profile = ProfessionalProfile.fromFirestore(profileDoc);

      // Calcular nueva calificación
      final newTotalReviews = profile.totalReviews + 1;
      final newRating =
          ((profile.rating * profile.totalReviews) + review.rating) /
              newTotalReviews;

      // Agregar la nueva reseña
      final updatedReviews = [...profile.reviews, review];

      // Actualizar el perfil
      batch.update(profileRef, {
        'reviews': updatedReviews.map((r) => r.toMap()).toList(),
        'rating': newRating,
        'totalReviews': newTotalReviews,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    } catch (e) {
      throw Exception('Error al agregar reseña: $e');
    }
  }

  // Activar/desactivar perfil profesional
  Future<void> toggleProfessionalProfileStatus(
      String profileId, bool isActive) async {
    try {
      await _profilesCollection.doc(profileId).update({
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error al cambiar estado del perfil: $e');
    }
  }

  // Obtener estadísticas del perfil profesional
  Future<Map<String, dynamic>> getProfessionalStats(String profileId) async {
    try {
      final profile = await getProfessionalProfileById(profileId);
      if (profile == null) {
        throw Exception('Perfil no encontrado');
      }

      return {
        'totalReviews': profile.totalReviews,
        'averageRating': profile.rating,
        'servicesOffered': profile.servicesOffered.length,
        'yearsOfExperience': profile.yearsOfExperience,
        'isVerified': profile.isVerified,
        'responseRate': 95, // Simulado - se puede calcular basado en mensajes
        'activeConsultations':
            12, // Simulado - se puede calcular basado en citas
      };
    } catch (e) {
      throw Exception('Error al obtener estadísticas: $e');
    }
  }

  // Stream para escuchar cambios en el perfil profesional
  Stream<ProfessionalProfile?> watchProfessionalProfile(String userId) {
    return _profilesCollection
        .where('userId', isEqualTo: userId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return ProfessionalProfile.fromFirestore(snapshot.docs.first);
      }
      return null;
    });
  }

  // Stream para escuchar todos los perfiles profesionales (para admin)
  Stream<List<ProfessionalProfile>> watchAllProfessionalProfiles() {
    return _profilesCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProfessionalProfile.fromFirestore(doc))
            .toList());
  }

  // Verificar si el usuario actual tiene un perfil profesional
  Future<bool> hasCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final profile = await getProfessionalProfileByUserId(user.uid);
    return profile != null;
  }

  // Obtener perfil del usuario actual
  Future<ProfessionalProfile?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    return await getProfessionalProfileByUserId(user.uid);
  }
}

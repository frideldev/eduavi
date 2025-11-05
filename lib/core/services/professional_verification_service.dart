import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/professional_verification.dart';
import '../models/professional_profile.dart';

class ProfessionalVerificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Colecciones
  static const String _verificationsCollection = 'professional_verifications';
  static const String _profilesCollection = 'professional_profiles';
  static const String _documentsCollection = 'verification_documents';

  // **CREATE - Crear nueva verificación**
  static Future<String> createVerification({
    required String professionalId,
    required String userId,
    Map<String, dynamic>? verificationData,
  }) async {
    try {
      final verification = ProfessionalVerification(
        id: '', // Se asignará automáticamente
        professionalId: professionalId,
        userId: userId,
        status: VerificationStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        verificationData: verificationData ?? {},
      );

      final docRef = await _firestore
          .collection(_verificationsCollection)
          .add(verification.toFirestore());

      return docRef.id;
    } catch (e) {
      throw Exception('Error al crear verificación: $e');
    }
  }

  // **READ - Obtener todas las verificaciones (con filtros)**
  static Stream<List<ProfessionalVerification>> getVerifications({
    VerificationStatus? status,
    int? limit,
  }) {
    try {
      Query query = _firestore.collection(_verificationsCollection);

      // Siempre empezamos con una consulta simple
      if (status != null) {
        print('🔍 Filtrando por status: ${status.value}');
        query = query.where('status', isEqualTo: status.value);
      } else {
        print('📋 Obteniendo todas las verificaciones');
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      return query.snapshots().map((snapshot) {
        print('📊 Documentos encontrados: ${snapshot.docs.length}');

        var docs = snapshot.docs.map((doc) {
          print('📄 Documento ID: ${doc.id}, Data: ${doc.data()}');
          return ProfessionalVerification.fromFirestore(doc);
        }).toList();

        // Ordenamos siempre manualmente para evitar problemas de índices
        docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        print('✅ Verificaciones procesadas: ${docs.length}');
        return docs;
      });
    } catch (e) {
      print('❌ Error al obtener verificaciones: $e');
      throw Exception('Error al obtener verificaciones: $e');
    }
  }

  // **READ - Obtener verificación por ID**
  static Future<ProfessionalVerification?> getVerificationById(
      String id) async {
    try {
      final doc =
          await _firestore.collection(_verificationsCollection).doc(id).get();

      if (doc.exists) {
        return ProfessionalVerification.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener verificación: $e');
    }
  }

  // **READ - Obtener verificación por profesional**
  static Future<ProfessionalVerification?> getVerificationByProfessional(
      String professionalId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_verificationsCollection)
          .where('professionalId', isEqualTo: professionalId)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return ProfessionalVerification.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener verificación del profesional: $e');
    }
  }

  // **UPDATE - Actualizar estado de verificación**
  // NUEVO ENFOQUE: Actualizar directamente el perfil profesional
  static Future<void> updateVerificationStatus(
    String
        profileId, // Ahora es el ID del perfil, no de una verificación separada
    VerificationStatus status, {
    String? reviewerId,
    String? reviewerName,
    String? notes,
  }) async {
    try {
      print('🔄 Actualizando verificación del perfil: $profileId');
      print('📝 Nuevo status: ${status.value}');

      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Actualizar campos de verificación según el status
      if (status == VerificationStatus.approved) {
        updates['isVerified'] = true;
        updates['verifiedAt'] = FieldValue.serverTimestamp();
        print('✅ Marcando perfil como verificado');
      } else if (status == VerificationStatus.rejected ||
          status == VerificationStatus.suspended) {
        updates['isVerified'] = false;
        updates['verifiedAt'] = null;
        print('❌ Marcando perfil como no verificado');
      } else {
        // pending o in_review
        updates['isVerified'] = false;
        updates['verifiedAt'] = null;
        print('⏳ Perfil en proceso de verificación');
      }

      // Actualizar el perfil profesional directamente
      await _firestore
          .collection(_profilesCollection)
          .doc(profileId)
          .update(updates);

      print('✅ Perfil actualizado exitosamente');
    } catch (e) {
      print('❌ Error al actualizar verificación: $e');
      throw Exception('Error al actualizar verificación: $e');
    }
  }

  // **DELETE - Eliminar verificación**
  static Future<void> deleteVerification(String verificationId) async {
    try {
      // Primero obtener la verificación para tener el professionalId
      final verification = await getVerificationById(verificationId);

      if (verification != null) {
        // Actualizar el perfil profesional como no verificado
        await _updateProfessionalProfileVerification(verificationId, false);

        // Eliminar documentos asociados
        final documentsSnapshot = await _firestore
            .collection(_documentsCollection)
            .where('verificationId', isEqualTo: verificationId)
            .get();

        for (var doc in documentsSnapshot.docs) {
          await doc.reference.delete();
        }

        // Eliminar la verificación
        await _firestore
            .collection(_verificationsCollection)
            .doc(verificationId)
            .delete();
      }
    } catch (e) {
      throw Exception('Error al eliminar verificación: $e');
    }
  }

  // **Obtener verificaciones con información del profesional**
  // NUEVO ENFOQUE: Trabajar directamente con professional_profiles
  static Stream<List<Map<String, dynamic>>>
      getVerificationsWithProfessionalInfo({
    VerificationStatus? status,
    int? limit,
  }) {
    try {
      print(
          '🚀 NUEVO ENFOQUE: Consultando perfiles profesionales para verificación');
      print('📂 Colección: $_profilesCollection (professional_profiles)');
      print('🎯 Status filtro: ${status?.value ?? 'todos'}');
      print('📊 Límite: ${limit ?? 'sin límite'}');

      // Trabajar directamente con professional_profiles
      Query query = _firestore.collection(_profilesCollection);

      // Filtrar por status de verificación
      if (status != null) {
        bool isVerifiedFilter = (status == VerificationStatus.approved);
        print('🔍 Filtrando perfiles por isVerified: $isVerifiedFilter');
        query = query.where('isVerified', isEqualTo: isVerifiedFilter);
      } else {
        print('📋 Obteniendo todos los perfiles profesionales');
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      return query.snapshots().map((snapshot) {
        print('📊 Perfiles profesionales encontrados: ${snapshot.docs.length}');
        List<Map<String, dynamic>> results = [];

        for (var doc in snapshot.docs) {
          print('📄 Procesando perfil ID: ${doc.id}');
          final profile = ProfessionalProfile.fromFirestore(doc);

          // Crear una verificación simulada basada en el perfil
          final verification = ProfessionalVerification(
            id: doc.id, // Usar el ID del perfil como ID de verificación
            professionalId: doc.id,
            userId: profile.userId,
            status: profile.isVerified
                ? VerificationStatus.approved
                : VerificationStatus.pending,
            createdAt: profile.createdAt,
            updatedAt: profile.updatedAt,
            verificationData: {
              'profession': profile.profession,
              'specialization': profile.specialization,
              'licenseNumber': profile.licenseNumber,
              'education': profile.education,
              'certifications': profile.certifications,
              'yearsOfExperience': profile.yearsOfExperience,
            },
            reviewerId: profile.isVerified ? 'admin' : null,
            reviewerName: profile.isVerified ? 'Administrador' : null,
            reviewedAt: profile.verifiedAt,
            reviewNotes: profile.isVerified
                ? 'Perfil verificado'
                : 'Pendiente de verificación',
            reviewAttempts: profile.isVerified ? 1 : 0,
          );

          print(
              '✅ Perfil procesado: ${profile.fullName} - Status: ${verification.status.value}');

          results.add({
            'verification': verification,
            'profile': profile,
          });
        }

        // Ordenar por fecha de actualización
        results.sort((a, b) {
          final profileA = a['profile'] as ProfessionalProfile;
          final profileB = b['profile'] as ProfessionalProfile;
          return profileB.updatedAt.compareTo(profileA.updatedAt);
        });

        print('✅ Resultados finales con perfiles: ${results.length}');
        return results;
      });
    } catch (e) {
      throw Exception('Error al obtener verificaciones con información: $e');
    }
  }

  // **Estadísticas de verificaciones**
  static Future<Map<String, int>> getVerificationStats() async {
    try {
      final stats = <String, int>{};

      for (final status in VerificationStatus.values) {
        final snapshot = await _firestore
            .collection(_verificationsCollection)
            .where('status', isEqualTo: status.value)
            .get();

        stats[status.value] = snapshot.docs.length;
      }

      // Total
      stats['total'] = stats.values.fold(0, (sum, count) => sum + count);

      return stats;
    } catch (e) {
      throw Exception('Error al obtener estadísticas: $e');
    }
  }

  // **PRIVATE - Actualizar estado de verificación en perfil profesional**
  static Future<void> _updateProfessionalProfileVerification(
      String verificationId, bool isVerified) async {
    try {
      final verification = await getVerificationById(verificationId);
      if (verification != null) {
        await _firestore
            .collection(_profilesCollection)
            .doc(verification.professionalId)
            .update({
          'isVerified': isVerified,
          'verifiedAt': isVerified ? DateTime.now() : null,
          'updatedAt': DateTime.now(),
        });
      }
    } catch (e) {
      print('Error al actualizar perfil profesional: $e');
    }
  }

  // **Búsqueda de verificaciones**
  static Future<List<Map<String, dynamic>>> searchVerifications({
    String? searchTerm,
    VerificationStatus? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      Query query = _firestore.collection(_verificationsCollection);

      // Filtros simples para evitar índices compuestos complejos
      if (status != null) {
        query = query.where('status', isEqualTo: status.value);
      } else if (fromDate != null && toDate != null) {
        // Solo filtrar por fechas si no hay filtro de status
        query = query
            .where('createdAt', isGreaterThanOrEqualTo: fromDate)
            .where('createdAt', isLessThanOrEqualTo: toDate);
      } else if (fromDate != null && toDate == null) {
        query = query.where('createdAt', isGreaterThanOrEqualTo: fromDate);
      } else if (toDate != null && fromDate == null) {
        query = query.where('createdAt', isLessThanOrEqualTo: toDate);
      }

      final snapshot = await query.get();
      List<Map<String, dynamic>> results = [];

      for (var doc in snapshot.docs) {
        final verification = ProfessionalVerification.fromFirestore(doc);

        // Obtener perfil profesional
        try {
          final profileDoc = await _firestore
              .collection(_profilesCollection)
              .doc(verification.professionalId)
              .get();

          ProfessionalProfile? profile;
          if (profileDoc.exists) {
            profile = ProfessionalProfile.fromFirestore(profileDoc);
          }

          // Filtrar por término de búsqueda si se proporciona
          if (searchTerm != null && searchTerm.isNotEmpty && profile != null) {
            final searchLower = searchTerm.toLowerCase();
            final matchesName =
                profile.fullName.toLowerCase().contains(searchLower);
            final matchesEmail =
                profile.email.toLowerCase().contains(searchLower);
            final matchesProfession =
                profile.profession.toLowerCase().contains(searchLower);

            if (!matchesName && !matchesEmail && !matchesProfession) {
              continue; // Skip this result
            }
          }

          results.add({
            'verification': verification,
            'profile': profile,
          });
        } catch (e) {
          // Agregar solo la verificación si hay error con el perfil
          results.add({
            'verification': verification,
            'profile': null,
          });
        }
      }

      return results;
    } catch (e) {
      throw Exception('Error en búsqueda: $e');
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/workshop.dart';

class WorkshopService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Colecciones
  static const String _workshopsCollection = 'workshops';
  static const String _enrollmentsCollection = 'workshop_enrollments';

  // **CREATE - Crear nuevo taller**
  static Future<String> createWorkshop({
    required String facilitatorId,
    required String facilitatorName,
    required String facilitatorProfession,
    required String title,
    required String description,
    required String shortDescription,
    required WorkshopCategory category,
    required DateTime startDate,
    required DateTime endDate,
    required int durationHours,
    required int maxParticipants,
    required double price,
    bool isFree = false,
    List<String> tags = const [],
    List<String> learningObjectives = const [],
    List<String> topics = const [],
    Map<String, dynamic> requirements = const {},
  }) async {
    try {
      final workshop = Workshop(
        id: '', // Se asignará automáticamente
        facilitatorId: facilitatorId,
        facilitatorName: facilitatorName,
        facilitatorProfession: facilitatorProfession,
        title: title,
        description: description,
        shortDescription: shortDescription,
        category: category,
        tags: tags,
        status: WorkshopStatus.draft,
        startDate: startDate,
        endDate: endDate,
        durationHours: durationHours,
        maxParticipants: maxParticipants,
        price: price,
        isFree: isFree,
        learningObjectives: learningObjectives,
        topics: topics,
        requirements: requirements,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final docRef = await _firestore
          .collection(_workshopsCollection)
          .add(workshop.toFirestore());

      return docRef.id;
    } catch (e) {
      throw Exception('Error al crear taller: $e');
    }
  }

  // **READ - Obtener talleres del facilitador**
  static Stream<List<Workshop>> getMyWorkshops(String facilitatorId) {
    try {
      return _firestore
          .collection(_workshopsCollection)
          .where('facilitatorId', isEqualTo: facilitatorId)
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) => Workshop.fromFirestore(doc)).toList();
      });
    } catch (e) {
      throw Exception('Error al obtener mis talleres: $e');
    }
  }

  // **READ - Obtener taller activo/próximo del facilitador**
  static Stream<Workshop?> getActiveWorkshop(String facilitatorId) {
    try {
      return _firestore
          .collection(_workshopsCollection)
          .where('facilitatorId', isEqualTo: facilitatorId)
          .where('status', whereIn: [
            WorkshopStatus.published.value,
            WorkshopStatus.inProgress.value
          ])
          .orderBy('startDate', descending: false)
          .limit(1)
          .snapshots()
          .map((snapshot) {
            if (snapshot.docs.isEmpty) return null;
            return Workshop.fromFirestore(snapshot.docs.first);
          });
    } catch (e) {
      throw Exception('Error al obtener taller activo: $e');
    }
  }

  // **READ - Explorar talleres públicos**
  static Stream<List<Workshop>> exploreWorkshops({
    WorkshopCategory? category,
    String? searchQuery,
    int limit = 20,
  }) {
    try {
      Query query = _firestore
          .collection(_workshopsCollection)
          .where('status', isEqualTo: WorkshopStatus.published.value);

      if (category != null) {
        query = query.where('category', isEqualTo: category.value);
      }

      query = query.orderBy('createdAt', descending: true).limit(limit);

      return query.snapshots().map((snapshot) {
        var workshops =
            snapshot.docs.map((doc) => Workshop.fromFirestore(doc)).toList();

        // Filtrar por búsqueda en el cliente para evitar índices complejos
        if (searchQuery != null && searchQuery.isNotEmpty) {
          final lowerQuery = searchQuery.toLowerCase();
          workshops = workshops.where((workshop) {
            return workshop.title.toLowerCase().contains(lowerQuery) ||
                workshop.description.toLowerCase().contains(lowerQuery) ||
                workshop.facilitatorName.toLowerCase().contains(lowerQuery) ||
                workshop.tags
                    .any((tag) => tag.toLowerCase().contains(lowerQuery));
          }).toList();
        }

        return workshops;
      });
    } catch (e) {
      throw Exception('Error al explorar talleres: $e');
    }
  }

  // **READ - Obtener talleres trending/populares**
  static Stream<List<Workshop>> getTrendingWorkshops({int limit = 10}) {
    try {
      return _firestore
          .collection(_workshopsCollection)
          .where('status', isEqualTo: WorkshopStatus.published.value)
          .orderBy('currentParticipants', descending: true)
          .orderBy('rating', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) => Workshop.fromFirestore(doc)).toList();
      });
    } catch (e) {
      throw Exception('Error al obtener talleres trending: $e');
    }
  }

  // **READ - Obtener estadísticas del facilitador**
  static Future<Map<String, dynamic>> getFacilitatorStats(
      String facilitatorId) async {
    try {
      final workshopsSnapshot = await _firestore
          .collection(_workshopsCollection)
          .where('facilitatorId', isEqualTo: facilitatorId)
          .get();

      final workshops = workshopsSnapshot.docs
          .map((doc) => Workshop.fromFirestore(doc))
          .toList();

      int totalWorkshops = workshops.length;
      int publishedWorkshops =
          workshops.where((w) => w.status == WorkshopStatus.published).length;
      int completedWorkshops =
          workshops.where((w) => w.status == WorkshopStatus.completed).length;
      int totalParticipants =
          workshops.fold(0, (sum, w) => sum + w.currentParticipants);
      double avgRating = workshops.where((w) => w.rating > 0).isEmpty
          ? 0.0
          : workshops
                  .where((w) => w.rating > 0)
                  .map((w) => w.rating)
                  .reduce((a, b) => a + b) /
              workshops.where((w) => w.rating > 0).length;

      return {
        'totalWorkshops': totalWorkshops,
        'publishedWorkshops': publishedWorkshops,
        'completedWorkshops': completedWorkshops,
        'totalParticipants': totalParticipants,
        'averageRating': avgRating,
        'activeWorkshops': workshops
            .where((w) => w.status == WorkshopStatus.inProgress)
            .length,
      };
    } catch (e) {
      throw Exception('Error al obtener estadísticas: $e');
    }
  }

  // **UPDATE - Actualizar taller**
  static Future<void> updateWorkshop(
      String workshopId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection(_workshopsCollection)
          .doc(workshopId)
          .update(updates);
    } catch (e) {
      throw Exception('Error al actualizar taller: $e');
    }
  }

  // **UPDATE - Cambiar estado del taller**
  static Future<void> updateWorkshopStatus(
      String workshopId, WorkshopStatus status) async {
    try {
      await updateWorkshop(workshopId, {
        'status': status.value,
      });
    } catch (e) {
      throw Exception('Error al actualizar estado del taller: $e');
    }
  }

  // **DELETE - Eliminar taller**
  static Future<void> deleteWorkshop(String workshopId) async {
    try {
      // Eliminar inscripciones relacionadas
      final enrollmentsSnapshot = await _firestore
          .collection(_enrollmentsCollection)
          .where('workshopId', isEqualTo: workshopId)
          .get();

      for (var doc in enrollmentsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Eliminar el taller
      await _firestore
          .collection(_workshopsCollection)
          .doc(workshopId)
          .delete();
    } catch (e) {
      throw Exception('Error al eliminar taller: $e');
    }
  }

  // **ENROLLMENT - Inscribirse a un taller**
  static Future<void> enrollInWorkshop(
    String workshopId,
    String userId,
    String userName,
  ) async {
    try {
      // Verificar si ya está inscrito
      final existingEnrollment = await _firestore
          .collection(_enrollmentsCollection)
          .where('workshopId', isEqualTo: workshopId)
          .where('userId', isEqualTo: userId)
          .get();

      if (existingEnrollment.docs.isNotEmpty) {
        throw Exception('Ya estás inscrito en este taller');
      }

      // Crear inscripción
      await _firestore.collection(_enrollmentsCollection).add({
        'workshopId': workshopId,
        'userId': userId,
        'userName': userName,
        'enrolledAt': FieldValue.serverTimestamp(),
        'status': 'active',
      });

      // Actualizar contador de participantes
      await _firestore.collection(_workshopsCollection).doc(workshopId).update({
        'currentParticipants': FieldValue.increment(1),
        'participantIds': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      throw Exception('Error al inscribirse al taller: $e');
    }
  }

  // **ENROLLMENT - Cancelar inscripción**
  static Future<void> unenrollFromWorkshop(
      String workshopId, String userId) async {
    try {
      // Eliminar inscripción
      final enrollmentSnapshot = await _firestore
          .collection(_enrollmentsCollection)
          .where('workshopId', isEqualTo: workshopId)
          .where('userId', isEqualTo: userId)
          .get();

      for (var doc in enrollmentSnapshot.docs) {
        await doc.reference.delete();
      }

      // Actualizar contador de participantes
      await _firestore.collection(_workshopsCollection).doc(workshopId).update({
        'currentParticipants': FieldValue.increment(-1),
        'participantIds': FieldValue.arrayRemove([userId]),
      });
    } catch (e) {
      throw Exception('Error al cancelar inscripción: $e');
    }
  }

  // **READ - Verificar si está inscrito**
  static Future<bool> isEnrolledInWorkshop(
      String workshopId, String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_enrollmentsCollection)
          .where('workshopId', isEqualTo: workshopId)
          .where('userId', isEqualTo: userId)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // **READ - Obtener talleres en los que está inscrito**
  static Stream<List<Workshop>> getEnrolledWorkshops(String userId) {
    try {
      return _firestore
          .collection(_enrollmentsCollection)
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'active')
          .snapshots()
          .asyncMap((enrollmentSnapshot) async {
        List<Workshop> workshops = [];

        for (var doc in enrollmentSnapshot.docs) {
          String workshopId = doc.data()['workshopId'];
          try {
            final workshopDoc = await _firestore
                .collection(_workshopsCollection)
                .doc(workshopId)
                .get();

            if (workshopDoc.exists) {
              workshops.add(Workshop.fromFirestore(workshopDoc));
            }
          } catch (e) {
            print('Error cargando taller $workshopId: $e');
          }
        }

        return workshops;
      });
    } catch (e) {
      throw Exception('Error al obtener talleres inscritos: $e');
    }
  }
}

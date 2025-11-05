import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/professional_resource.dart';

class ResourceService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Colecciones
  static const String _resourcesCollection = 'professional_resources';
  static const String _downloadsCollection = 'resource_downloads';

  // **CREATE - Crear nuevo recurso**
  static Future<String> createResource({
    required String authorId,
    required String authorName,
    required String authorProfession,
    required String title,
    required String description,
    required String shortDescription,
    required ResourceType type,
    required ResourceCategory category,
    List<String> tags = const [],
    List<String> targetAges = const [],
    String difficulty = 'Básico',
  }) async {
    try {
      final resource = ProfessionalResource(
        id: '', // Se asignará automáticamente
        authorId: authorId,
        authorName: authorName,
        authorProfession: authorProfession,
        title: title,
        description: description,
        shortDescription: shortDescription,
        type: type,
        category: category,
        tags: tags,
        status: ResourceStatus.draft,
        targetAges: targetAges,
        difficulty: difficulty,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final docRef = await _firestore
          .collection(_resourcesCollection)
          .add(resource.toFirestore());

      return docRef.id;
    } catch (e) {
      throw Exception('Error al crear recurso: $e');
    }
  }

  // **READ - Obtener recursos del autor**
  static Stream<List<ProfessionalResource>> getMyResources(String authorId) {
    try {
      return _firestore
          .collection(_resourcesCollection)
          .where('authorId', isEqualTo: authorId)
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => ProfessionalResource.fromFirestore(doc))
            .toList();
      });
    } catch (e) {
      throw Exception('Error al obtener mis recursos: $e');
    }
  }

  // **READ - Obtener recursos destacados del autor**
  static Stream<ProfessionalResource?> getFeaturedResource(String authorId) {
    try {
      return _firestore
          .collection(_resourcesCollection)
          .where('authorId', isEqualTo: authorId)
          .where('status', isEqualTo: ResourceStatus.approved.value)
          .where('isFeatured', isEqualTo: true)
          .orderBy('publishedAt', descending: true)
          .limit(1)
          .snapshots()
          .map((snapshot) {
        if (snapshot.docs.isEmpty) return null;
        return ProfessionalResource.fromFirestore(snapshot.docs.first);
      });
    } catch (e) {
      // Si falla por índices, obtener el más reciente aprobado
      return _firestore
          .collection(_resourcesCollection)
          .where('authorId', isEqualTo: authorId)
          .where('status', isEqualTo: ResourceStatus.approved.value)
          .orderBy('updatedAt', descending: true)
          .limit(1)
          .snapshots()
          .map((snapshot) {
        if (snapshot.docs.isEmpty) return null;
        return ProfessionalResource.fromFirestore(snapshot.docs.first);
      });
    }
  }

  // **READ - Explorar recursos públicos**
  static Stream<List<ProfessionalResource>> exploreResources({
    ResourceCategory? category,
    ResourceType? type,
    String? searchQuery,
    int limit = 20,
  }) {
    try {
      Query query = _firestore
          .collection(_resourcesCollection)
          .where('status', isEqualTo: ResourceStatus.approved.value);

      if (category != null) {
        query = query.where('category', isEqualTo: category.value);
      }

      if (type != null) {
        query = query.where('type', isEqualTo: type.value);
      }

      query = query.orderBy('publishedAt', descending: true).limit(limit);

      return query.snapshots().map((snapshot) {
        var resources = snapshot.docs
            .map((doc) => ProfessionalResource.fromFirestore(doc))
            .toList();

        // Filtrar por búsqueda en el cliente
        if (searchQuery != null && searchQuery.isNotEmpty) {
          final lowerQuery = searchQuery.toLowerCase();
          resources = resources.where((resource) {
            return resource.title.toLowerCase().contains(lowerQuery) ||
                resource.description.toLowerCase().contains(lowerQuery) ||
                resource.authorName.toLowerCase().contains(lowerQuery) ||
                resource.tags
                    .any((tag) => tag.toLowerCase().contains(lowerQuery));
          }).toList();
        }

        return resources;
      });
    } catch (e) {
      throw Exception('Error al explorar recursos: $e');
    }
  }

  // **READ - Obtener recursos populares/trending**
  static Stream<List<ProfessionalResource>> getTrendingResources(
      {int limit = 10}) {
    try {
      return _firestore
          .collection(_resourcesCollection)
          .where('status', isEqualTo: ResourceStatus.approved.value)
          .orderBy('downloadCount', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => ProfessionalResource.fromFirestore(doc))
            .toList();
      });
    } catch (e) {
      // Fallback: ordenar por fecha de publicación
      return _firestore
          .collection(_resourcesCollection)
          .where('status', isEqualTo: ResourceStatus.approved.value)
          .orderBy('publishedAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => ProfessionalResource.fromFirestore(doc))
            .toList();
      });
    }
  }

  // **READ - Obtener recursos por categoría**
  static Stream<List<ProfessionalResource>> getResourcesByCategory(
    ResourceCategory category, {
    int limit = 10,
  }) {
    try {
      return _firestore
          .collection(_resourcesCollection)
          .where('status', isEqualTo: ResourceStatus.approved.value)
          .where('category', isEqualTo: category.value)
          .orderBy('publishedAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => ProfessionalResource.fromFirestore(doc))
            .toList();
      });
    } catch (e) {
      throw Exception('Error al obtener recursos por categoría: $e');
    }
  }

  // **READ - Obtener estadísticas del autor**
  static Future<Map<String, dynamic>> getAuthorStats(String authorId) async {
    try {
      final resourcesSnapshot = await _firestore
          .collection(_resourcesCollection)
          .where('authorId', isEqualTo: authorId)
          .get();

      final resources = resourcesSnapshot.docs
          .map((doc) => ProfessionalResource.fromFirestore(doc))
          .toList();

      int totalResources = resources.length;
      int publishedResources =
          resources.where((r) => r.status == ResourceStatus.approved).length;
      int totalDownloads = resources.fold(0, (sum, r) => sum + r.downloadCount);
      int totalViews = resources.fold(0, (sum, r) => sum + r.viewCount);
      double avgRating = resources.where((r) => r.rating > 0).isEmpty
          ? 0.0
          : resources
                  .where((r) => r.rating > 0)
                  .map((r) => r.rating)
                  .reduce((a, b) => a + b) /
              resources.where((r) => r.rating > 0).length;

      return {
        'totalResources': totalResources,
        'publishedResources': publishedResources,
        'totalDownloads': totalDownloads,
        'totalViews': totalViews,
        'averageRating': avgRating,
        'pendingResources': resources
            .where((r) => r.status == ResourceStatus.pendingReview)
            .length,
      };
    } catch (e) {
      throw Exception('Error al obtener estadísticas: $e');
    }
  }

  // **UPDATE - Actualizar recurso**
  static Future<void> updateResource(
      String resourceId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection(_resourcesCollection)
          .doc(resourceId)
          .update(updates);
    } catch (e) {
      throw Exception('Error al actualizar recurso: $e');
    }
  }

  // **UPDATE - Cambiar estado del recurso**
  static Future<void> updateResourceStatus(
      String resourceId, ResourceStatus status) async {
    try {
      final updates = <String, dynamic>{
        'status': status.value,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (status == ResourceStatus.approved) {
        updates['publishedAt'] = FieldValue.serverTimestamp();
      }

      await _firestore
          .collection(_resourcesCollection)
          .doc(resourceId)
          .update(updates);
    } catch (e) {
      throw Exception('Error al actualizar estado del recurso: $e');
    }
  }

  // **UPDATE - Incrementar contador de descarga**
  static Future<void> incrementDownloadCount(
      String resourceId, String userId) async {
    try {
      // Registrar la descarga
      await _firestore.collection(_downloadsCollection).add({
        'resourceId': resourceId,
        'userId': userId,
        'downloadedAt': FieldValue.serverTimestamp(),
      });

      // Incrementar contador
      await _firestore.collection(_resourcesCollection).doc(resourceId).update({
        'downloadCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Error al registrar descarga: $e');
    }
  }

  // **UPDATE - Incrementar contador de vista**
  static Future<void> incrementViewCount(String resourceId) async {
    try {
      await _firestore.collection(_resourcesCollection).doc(resourceId).update({
        'viewCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Error al incrementar vista: $e');
    }
  }

  // **DELETE - Eliminar recurso**
  static Future<void> deleteResource(String resourceId) async {
    try {
      // Eliminar descargas relacionadas
      final downloadsSnapshot = await _firestore
          .collection(_downloadsCollection)
          .where('resourceId', isEqualTo: resourceId)
          .get();

      for (var doc in downloadsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Eliminar el recurso
      await _firestore
          .collection(_resourcesCollection)
          .doc(resourceId)
          .delete();
    } catch (e) {
      throw Exception('Error al eliminar recurso: $e');
    }
  }

  // **READ - Verificar si el usuario ya descargó el recurso**
  static Future<bool> hasUserDownloaded(
      String resourceId, String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_downloadsCollection)
          .where('resourceId', isEqualTo: resourceId)
          .where('userId', isEqualTo: userId)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // **READ - Obtener recursos descargados por el usuario**
  static Stream<List<ProfessionalResource>> getDownloadedResources(
      String userId) {
    try {
      return _firestore
          .collection(_downloadsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('downloadedAt', descending: true)
          .snapshots()
          .asyncMap((downloadSnapshot) async {
        List<ProfessionalResource> resources = [];

        for (var doc in downloadSnapshot.docs) {
          String resourceId = doc.data()['resourceId'];
          try {
            final resourceDoc = await _firestore
                .collection(_resourcesCollection)
                .doc(resourceId)
                .get();

            if (resourceDoc.exists) {
              resources.add(ProfessionalResource.fromFirestore(resourceDoc));
            }
          } catch (e) {
            print('Error cargando recurso $resourceId: $e');
          }
        }

        return resources;
      });
    } catch (e) {
      throw Exception('Error al obtener recursos descargados: $e');
    }
  }
}

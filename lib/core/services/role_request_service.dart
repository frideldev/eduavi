import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Servicio para manejar solicitudes de cambio de rol
class RoleRequestService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Crear una nueva solicitud de cambio de rol
  static Future<bool> createRoleRequest({
    required String requestedRole,
    String? reason,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      // Obtener información actual del usuario
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        throw Exception('Usuario no encontrado en Firestore');
      }

      final userData = userDoc.data()!;
      final currentRole = userData['role'] ?? 'parent';

      // Verificar si ya existe una solicitud pendiente
      final existingRequest = await _firestore
          .collection('role_requests')
          .where('userId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'pending')
          .get();

      if (existingRequest.docs.isNotEmpty) {
        throw Exception('Ya tienes una solicitud pendiente');
      }

      // Crear la solicitud
      await _firestore.collection('role_requests').add({
        'userId': user.uid,
        'userEmail': user.email,
        'userName': userData['displayName'] ?? user.displayName,
        'currentRole': currentRole,
        'requestedRole': requestedRole,
        'status': 'pending',
        'reason': reason,
        'createdAt': FieldValue.serverTimestamp(),
        'approvedAt': null,
        'rejectedAt': null,
        'approvedBy': null,
        'rejectedBy': null,
        'rejectionReason': null,
      });

      return true;
    } catch (e) {
      print('Error al crear solicitud de rol: $e');
      return false;
    }
  }

  /// Verificar si el usuario tiene solicitudes pendientes
  static Future<bool> hasActiveroleRequest() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final snapshot = await _firestore
          .collection('role_requests')
          .where('userId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'pending')
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error verificando solicitudes: $e');
      return false;
    }
  }

  /// Obtener solicitudes del usuario actual
  static Future<List<Map<String, dynamic>>> getUserRoleRequests() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return [];

      final snapshot = await _firestore
          .collection('role_requests')
          .where('userId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error obteniendo solicitudes del usuario: $e');
      return [];
    }
  }

  /// Cancelar solicitud pendiente
  static Future<bool> cancelPendingRequest() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final snapshot = await _firestore
          .collection('role_requests')
          .where('userId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'pending')
          .get();

      if (snapshot.docs.isEmpty) return false;

      // Cancelar todas las solicitudes pendientes (normalmente solo debería haber una)
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {
          'status': 'cancelled',
          'cancelledAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      return true;
    } catch (e) {
      print('Error cancelando solicitud: $e');
      return false;
    }
  }

  /// Stream para escuchar cambios en las solicitudes del usuario
  static Stream<List<Map<String, dynamic>>> watchUserRoleRequests() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('role_requests')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }
}

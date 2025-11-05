import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/admin_app_user.dart';
import '../models/admin_role_request.dart';

class AdminUserProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<AdminAppUser> _users = [];
  List<AdminRoleRequest> _roleRequests = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AdminAppUser> get users => _users;
  List<AdminRoleRequest> get roleRequests => _roleRequests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Obtener todos los usuarios
  Future<void> fetchUsers() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      QuerySnapshot snapshot = await _firestore.collection('users').get();

      _users = snapshot.docs.map((doc) {
        return AdminAppUser.fromFirestore(
            doc.data() as Map<String, dynamic>, doc.id);
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al cargar usuarios: $e';
      notifyListeners();
    }
  }

  // Obtener solicitudes de cambio de rol pendientes
  Future<void> fetchRoleRequests() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      QuerySnapshot snapshot = await _firestore
          .collection('role_requests')
          .orderBy('createdAt', descending: true)
          .get();

      _roleRequests = snapshot.docs.map((doc) {
        return AdminRoleRequest.fromFirestore(
            doc.data() as Map<String, dynamic>, doc.id);
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al cargar solicitudes: $e';
      notifyListeners();
    }
  }

  // Aprobar solicitud de cambio de rol
  Future<bool> approveRoleRequest(
      String requestId, String userId, String newRole) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Iniciar una transacción para actualizar tanto la solicitud como el usuario
      await _firestore.runTransaction((transaction) async {
        // Actualizar la solicitud
        DocumentReference requestRef =
            _firestore.collection('role_requests').doc(requestId);
        transaction.update(requestRef, {
          'status': 'approved',
          'approvedAt': FieldValue.serverTimestamp(),
          'approvedBy': 'admin',
        });

        // Actualizar el rol del usuario
        DocumentReference userRef = _firestore.collection('users').doc(userId);
        transaction.update(userRef, {
          'role': newRole,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

      // Refrescar los datos
      await fetchRoleRequests();
      await fetchUsers();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al aprobar solicitud: $e';
      notifyListeners();
      return false;
    }
  }

  // Rechazar solicitud de cambio de rol
  Future<void> rejectRoleRequest(String requestId, String reason) async {
    try {
      await _firestore.collection('role_requests').doc(requestId).update({
        'status': 'rejected',
        'rejectionReason': reason,
        'reviewedAt': FieldValue.serverTimestamp(),
      });

      // Recargar solicitudes
      await fetchRoleRequests();
    } catch (e) {
      print('Error al rechazar solicitud: $e');
      rethrow;
    }
  }

  // Actualizar rol de usuario directamente
  Future<void> updateUserRole(String userId, String newRole) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'role': newRole,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Recargar usuarios
      await fetchUsers();
    } catch (e) {
      print('Error al actualizar rol de usuario: $e');
      rethrow;
    }
  }

  // Actualizar usuario
  Future<bool> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      _isLoading = true;
      notifyListeners();

      data['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection('users').doc(userId).update(data);

      // Refrescar los datos
      await fetchUsers();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al actualizar usuario: $e';
      notifyListeners();
      return false;
    }
  }

  // Eliminar usuario
  Future<bool> deleteUser(String userId) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('users').doc(userId).delete();

      // Refrescar los datos
      await fetchUsers();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al eliminar usuario: $e';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

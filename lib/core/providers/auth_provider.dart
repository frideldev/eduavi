import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

/// Provider para manejar el estado de autenticación
class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  /// Usuario actual
  User? get user => _user;

  /// Estado de carga
  bool get isLoading => _isLoading;

  /// Mensaje de error
  String? get errorMessage => _errorMessage;

  /// Verificar si el usuario está autenticado
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    // Escuchar cambios en el estado de autenticación
    AuthService.authStateChanges.listen((User? user) {
      _user = user;
      notifyListeners();
    });
  }

  /// Registrar con email y contraseña
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final credential = await AuthService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );

      if (credential?.user != null) {
        // Enviar email de verificación
        await AuthService.sendEmailVerification();
        return true;
      }

      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Iniciar sesión con email y contraseña
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final credential = await AuthService.signInWithEmail(
        email: email,
        password: password,
      );

      return credential?.user != null;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Iniciar sesión con Google
  Future<bool> signInWithGoogle() async {
    try {
      _setLoading(true);
      _clearError();

      final credential = await AuthService.signInWithGoogle();

      return credential?.user != null;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Cerrar sesión
  Future<void> signOut() async {
    try {
      _setLoading(true);
      _clearError();

      await AuthService.signOut();

      // Limpiar estado local inmediatamente
      _user = null;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// Enviar email para restablecer contraseña
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _setLoading(true);
      _clearError();

      await AuthService.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Reenviar email de verificación
  Future<bool> resendEmailVerification() async {
    try {
      _setLoading(true);
      _clearError();

      await AuthService.sendEmailVerification();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Recargar información del usuario
  Future<void> reloadUser() async {
    try {
      await AuthService.reloadUser();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  /// Establecer estado de carga
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Establecer mensaje de error
  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  /// Limpiar mensaje de error
  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Limpiar error manualmente
  void clearError() {
    _clearError();
  }
}

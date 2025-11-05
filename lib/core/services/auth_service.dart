import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Servicio de autenticación para manejar Firebase Auth y Google Sign-In
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId:
        '956642176487-4s1qgnk1eqvlaoa9req6t9hadq1qpiic.apps.googleusercontent.com',
    scopes: ['email'],
  );

  /// Usuario actual
  static User? get currentUser => _auth.currentUser;

  /// Stream del estado de autenticación
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Registrar con email y contraseña
  static Future<UserCredential?> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        // Actualizar el nombre de usuario si se proporciona
        if (displayName != null) {
          await user.updateDisplayName(displayName);
        }

        // 🔥 AUTOMATIZACIÓN: Crear documento en Firestore automáticamente
        await _createUserDocument(user, displayName);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Iniciar sesión con email y contraseña
  static Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Iniciar sesión con Google
  static Future<UserCredential?> signInWithGoogle() async {
    try {
      // Limpiar cualquier sesión anterior
      await _googleSignIn.signOut();

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        throw AuthException('Inicio de sesión cancelado');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Verificar que tenemos los tokens necesarios
      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        throw AuthException('Error obteniendo tokens de Google');
      }

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);

      // 🔥 AUTOMATIZACIÓN: Crear documento si es primera vez con Google
      final user = userCredential.user;
      if (user != null) {
        await _createUserDocumentIfNotExists(user);
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      await _googleSignIn.signOut(); // Limpiar en caso de error
      throw _handleAuthException(e);
    } catch (e) {
      await _googleSignIn.signOut(); // Limpiar en caso de error
      if (e is AuthException) {
        throw e;
      }
      throw AuthException('Error con Google Sign-In: ${e.toString()}');
    }
  }

  /// Cerrar sesión
  static Future<void> signOut() async {
    try {
      // Sign out from Google if signed in
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }

      // Sign out from Firebase
      await _auth.signOut();
    } catch (e) {
      throw AuthException('Error al cerrar sesión: ${e.toString()}');
    }
  }

  /// Enviar email de verificación
  static Future<void> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Enviar email para restablecer contraseña
  static Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Verificar si el email está verificado
  static bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  /// Recargar información del usuario
  static Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }

  /// 🔥 AUTOMATIZACIÓN: Crear documento de usuario en Firestore
  static Future<void> _createUserDocument(
      User user, String? displayName) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'email': user.email,
        'displayName':
            displayName ?? user.displayName ?? user.email?.split('@').first,
        'role': 'parent', // Rol por defecto
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Log error but don't fail the registration
      print('Error creando documento de usuario: $e');
    }
  }

  /// 🔥 AUTOMATIZACIÓN: Crear documento solo si no existe (para Google Sign-In)
  static Future<void> _createUserDocumentIfNotExists(User user) async {
    try {
      final docSnapshot =
          await _firestore.collection('users').doc(user.uid).get();

      if (!docSnapshot.exists) {
        await _firestore.collection('users').doc(user.uid).set({
          'email': user.email,
          'displayName': user.displayName ?? user.email?.split('@').first,
          'role': 'parent', // Rol por defecto
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      // Log error but don't fail the sign-in
      print('Error creando documento de usuario: $e');
    }
  }

  /// Manejar excepciones de Firebase Auth
  static AuthException _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return AuthException('La contraseña es muy débil');
      case 'email-already-in-use':
        return AuthException('Este email ya está registrado');
      case 'invalid-email':
        return AuthException('El formato del email es inválido');
      case 'user-not-found':
        return AuthException('No existe una cuenta con este email');
      case 'wrong-password':
        return AuthException('Contraseña incorrecta');
      case 'user-disabled':
        return AuthException('Esta cuenta ha sido deshabilitada');
      case 'too-many-requests':
        return AuthException('Demasiados intentos. Inténtalo más tarde');
      case 'operation-not-allowed':
        return AuthException('Operación no permitida');
      case 'invalid-credential':
        return AuthException('Credenciales inválidas');
      default:
        return AuthException('Error de autenticación: ${e.message}');
    }
  }
}

/// Excepción personalizada para errores de autenticación
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

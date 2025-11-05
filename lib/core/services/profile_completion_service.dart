import 'package:firebase_auth/firebase_auth.dart';
import '../services/professional_profile_service.dart';
import '../services/professional_verification_service.dart';
import '../models/professional_profile.dart';
import '../models/professional_verification.dart';

class ProfileCompletionService {
  static final ProfessionalProfileService _profileService =
      ProfessionalProfileService();
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Verifica si el usuario actual tiene un perfil profesional completo
  static Future<bool> hasCompleteProfile() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final profile = await _profileService.getCurrentUserProfile();
      return _isProfileComplete(profile);
    } catch (e) {
      print('Error verificando perfil completo: $e');
      return false;
    }
  }

  /// Verifica si un perfil está completo
  static bool _isProfileComplete(ProfessionalProfile? profile) {
    if (profile == null) return false;

    // Verificar campos esenciales para un perfil completo
    return profile.firstName.isNotEmpty &&
        profile.lastName.isNotEmpty &&
        profile.profession.isNotEmpty &&
        profile.specialization.isNotEmpty &&
        profile.licenseNumber.isNotEmpty &&
        profile.phone.isNotEmpty &&
        profile.city.isNotEmpty &&
        profile.yearsOfExperience > 0;
  }

  /// Stream que notifica cambios en el estado del perfil
  static Stream<bool> profileCompletionStream() {
    return Stream.periodic(const Duration(seconds: 5))
        .asyncMap((_) => hasCompleteProfile());
  }

  /// Cache para evitar múltiples llamadas a Firebase
  static bool? _cachedProfileCompletion;
  static DateTime? _lastCheck;

  /// Versión optimizada con cache
  static Future<bool> hasCompleteProfileCached() async {
    final now = DateTime.now();

    // Si tenemos cache y es reciente (menos de 30 segundos), usarlo
    if (_cachedProfileCompletion != null &&
        _lastCheck != null &&
        now.difference(_lastCheck!).inSeconds < 30) {
      return _cachedProfileCompletion!;
    }

    // Obtener nuevo valor y cachearlo
    final isComplete = await hasCompleteProfile();
    _cachedProfileCompletion = isComplete;
    _lastCheck = now;

    return isComplete;
  }

  /// Invalida el cache (llamar después de actualizar el perfil)
  static void invalidateCache() {
    _cachedProfileCompletion = null;
    _lastCheck = null;
  }

  /// Verifica y crea automáticamente una solicitud de verificación si es necesario
  static Future<void> checkAndCreateVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final profile = await _profileService.getCurrentUserProfile();
      if (profile == null || !_isProfileComplete(profile)) return;

      // Verificar si ya existe una verificación para este profesional
      final existingVerification =
          await ProfessionalVerificationService.getVerificationByProfessional(
              profile.id);

      if (existingVerification == null) {
        // Crear nueva verificación
        await ProfessionalVerificationService.createVerification(
          professionalId: profile.id,
          userId: user.uid,
          verificationData: {
            'profile_completion_date': DateTime.now().toIso8601String(),
            'auto_created': true,
          },
        );

        print('Verificación creada automáticamente para ${profile.fullName}');
      }
    } catch (e) {
      print('Error creando verificación automática: $e');
    }
  }

  /// Obtiene el estado de verificación del perfil actual
  static Future<VerificationStatus?> getVerificationStatus() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final profile = await _profileService.getCurrentUserProfile();
      if (profile == null) return null;

      final verification =
          await ProfessionalVerificationService.getVerificationByProfessional(
              profile.id);

      return verification?.status;
    } catch (e) {
      print('Error obteniendo estado de verificación: $e');
      return null;
    }
  }

  /// Verifica si el perfil está en estado de "verificación pendiente"
  static Future<bool> isVerificationPending() async {
    final status = await getVerificationStatus();
    return status == VerificationStatus.pending ||
        status == VerificationStatus.inReview;
  }
}

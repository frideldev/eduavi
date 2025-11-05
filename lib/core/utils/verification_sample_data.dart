import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/professional_verification.dart';
import '../models/professional_profile.dart';

class VerificationSampleData {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Crear datos de ejemplo para verificaciones profesionales
  static Future<void> createSampleVerifications() async {
    try {
      print('Creando datos de ejemplo para verificaciones...');

      // Lista de profesionales de ejemplo
      final sampleProfessionals = [
        {
          'profile': {
            'firstName': 'Dr. María',
            'lastName': 'González Rodriguez',
            'email': 'maria.gonzalez@example.com',
            'phone': '+57 300 123 4567',
            'profession': 'Psicóloga Clínica',
            'specialization': 'Trastornos del Espectro Autista',
            'description':
                'Psicóloga especializada en diagnóstico y tratamiento de TEA con más de 10 años de experiencia trabajando con niños y familias.',
            'education':
                'Universidad Nacional - Psicología, Especialización en Psicología Clínica Infantil',
            'certifications': [
              'Certificación ADOS-2',
              'Terapia ABA',
              'Análisis de Conducta'
            ],
            'languages': ['Español', 'Inglés'],
            'yearsOfExperience': 12,
            'licenseNumber': 'PSI-2023-001234',
            'clinicOrInstitution': 'Centro de Desarrollo Infantil Esperanza',
            'address': 'Calle 123 #45-67',
            'city': 'Bogotá',
            'state': 'Cundinamarca',
            'servicesOffered': [
              'Evaluación diagnóstica',
              'Terapia individual',
              'Orientación familiar'
            ],
            'pricing': {
              'consultation': 150000,
              'therapy_session': 120000,
              'diagnostic_evaluation': 400000,
            },
          },
          'verificationStatus': VerificationStatus.pending,
          'documentsUploaded': [
            'licencia_profesional.pdf',
            'certificado_especializacion.pdf'
          ],
          'daysAgo': 5,
        },
        {
          'profile': {
            'firstName': 'Lic. Carlos',
            'lastName': 'Ruiz Méndez',
            'email': 'carlos.ruiz@therapy.com',
            'phone': '+57 314 567 8901',
            'profession': 'Terapeuta Ocupacional',
            'specialization': 'Integración Sensorial',
            'description':
                'Terapeuta ocupacional con experiencia en integración sensorial y desarrollo de habilidades motoras en niños con necesidades especiales.',
            'education': 'Universidad del Rosario - Terapia Ocupacional',
            'certifications': [
              'Certificación en Integración Sensorial',
              'Neurodesarrollo'
            ],
            'languages': ['Español'],
            'yearsOfExperience': 8,
            'licenseNumber': 'TO-2023-005678',
            'clinicOrInstitution': 'Clínica de Rehabilitación San Miguel',
            'address': 'Carrera 15 #30-45',
            'city': 'Medellín',
            'state': 'Antioquia',
            'servicesOffered': [
              'Terapia ocupacional',
              'Evaluación sensorial',
              'Terapia de grupo'
            ],
            'pricing': {
              'consultation': 120000,
              'therapy_session': 100000,
              'group_therapy': 80000,
            },
          },
          'verificationStatus': VerificationStatus.inReview,
          'documentsUploaded': [
            'licencia_to.pdf',
            'certificado_universidad.pdf',
            'cedula.pdf'
          ],
          'daysAgo': 3,
          'reviewerName': 'Admin Sistema',
          'reviewNotes':
              'Documentos en revisión. Pendiente validación de certificaciones.',
        },
        {
          'profile': {
            'firstName': 'Dra. Ana',
            'lastName': 'Morales Silva',
            'email': 'ana.morales@fonoaudiologia.co',
            'phone': '+57 320 987 6543',
            'profession': 'Fonoaudióloga',
            'specialization': 'Retraso del Lenguaje',
            'description':
                'Fonoaudióloga especializada en trastornos del lenguaje y comunicación en población infantil.',
            'education':
                'Universidad Manuela Beltrán - Fonoaudiología, Maestría en Neurociencias',
            'certifications': [
              'PROMPT',
              'Terapia Miofuncional',
              'Comunicación Aumentativa'
            ],
            'languages': ['Español', 'Inglés', 'Lengua de Señas'],
            'yearsOfExperience': 15,
            'licenseNumber': 'FONO-2023-009876',
            'clinicOrInstitution': 'Centro de Comunicación y Lenguaje',
            'address': 'Avenida 68 #123-45',
            'city': 'Cali',
            'state': 'Valle del Cauca',
            'servicesOffered': [
              'Terapia de lenguaje',
              'Evaluación comunicativa',
              'Terapia familiar'
            ],
            'pricing': {
              'consultation': 140000,
              'therapy_session': 110000,
              'family_therapy': 160000,
            },
          },
          'verificationStatus': VerificationStatus.pending,
          'documentsUploaded': ['licencia_fono.pdf', 'titulo_maestria.pdf'],
          'daysAgo': 7,
        },
        {
          'profile': {
            'firstName': 'Mg. Luis',
            'lastName': 'Herrera Castillo',
            'email': 'luis.herrera@aba.center',
            'phone': '+57 310 456 7890',
            'profession': 'Analista de Conducta',
            'specialization': 'Análisis de Conducta Aplicado (ABA)',
            'description':
                'Magíster en Análisis de Conducta con certificación internacional BCBA, especializado en intervención temprana.',
            'education':
                'Universidad de los Andes - Psicología, Maestría en Análisis de Conducta (Florida Tech)',
            'certifications': [
              'BCBA',
              'RBT Supervisor',
              'Early Intensive Behavioral Intervention'
            ],
            'languages': ['Español', 'Inglés'],
            'yearsOfExperience': 6,
            'licenseNumber': 'BCBA-2023-12345',
            'clinicOrInstitution': 'Centro ABA Colombia',
            'address': 'Zona Rosa, Calle 82 #12-34',
            'city': 'Bogotá',
            'state': 'Cundinamarca',
            'servicesOffered': [
              'Análisis funcional',
              'Programa ABA',
              'Capacitación padres'
            ],
            'pricing': {
              'consultation': 180000,
              'aba_session': 150000,
              'parent_training': 200000,
            },
          },
          'verificationStatus': VerificationStatus.rejected,
          'documentsUploaded': ['bcba_certificate.pdf', 'transcript.pdf'],
          'daysAgo': 10,
          'reviewerName': 'Admin Principal',
          'reviewNotes':
              'Certificación BCBA no pudo ser verificada con la entidad emisora. Favor reenviar documentación oficial.',
        },
        {
          'profile': {
            'firstName': 'Dra. Sofía',
            'lastName': 'Vargas López',
            'email': 'sofia.vargas@pediatria.com',
            'phone': '+57 305 234 5678',
            'profession': 'Pediatra',
            'specialization': 'Neurodesarrollo',
            'description':
                'Pediatra con subespecialidad en neurodesarrollo, experta en diagnóstico temprano de trastornos del desarrollo.',
            'education':
                'Universidad Javeriana - Medicina, Especialización en Pediatría, Subespecialización en Neurodesarrollo',
            'certifications': [
              'Certificación en ADOS-2',
              'M-CHAT',
              'Escalas de Desarrollo'
            ],
            'languages': ['Español', 'Inglés', 'Francés'],
            'yearsOfExperience': 18,
            'licenseNumber': 'MED-2023-567890',
            'clinicOrInstitution': 'Hospital Universitario San Ignacio',
            'address': 'Carrera 7 #40-62',
            'city': 'Bogotá',
            'state': 'Cundinamarca',
            'servicesOffered': [
              'Consulta especializada',
              'Diagnóstico TEA',
              'Seguimiento desarrollo'
            ],
            'pricing': {
              'consultation': 250000,
              'specialized_evaluation': 500000,
              'follow_up': 200000,
            },
          },
          'verificationStatus': VerificationStatus.approved,
          'documentsUploaded': [
            'licencia_medica.pdf',
            'certificado_pediatria.pdf',
            'subespecializacion.pdf'
          ],
          'daysAgo': 2,
          'reviewerName': 'Dr. Admin',
          'reviewNotes':
              'Documentación completa y verificada. Profesional altamente calificado.',
        },
      ];

      // Crear los perfiles y verificaciones
      for (var i = 0; i < sampleProfessionals.length; i++) {
        final sample = sampleProfessionals[i];
        final profileData = sample['profile'] as Map<String, dynamic>;

        // Crear el perfil profesional
        final profileId = 'sample_professional_$i';
        final userId = 'sample_user_$i';

        final profile = ProfessionalProfile(
          id: profileId,
          userId: userId,
          firstName: profileData['firstName'],
          lastName: profileData['lastName'],
          email: profileData['email'],
          phone: profileData['phone'],
          profession: profileData['profession'],
          specialization: profileData['specialization'],
          description: profileData['description'],
          education: profileData['education'],
          certifications: List<String>.from(profileData['certifications']),
          languages: List<String>.from(profileData['languages']),
          yearsOfExperience: profileData['yearsOfExperience'],
          licenseNumber: profileData['licenseNumber'],
          clinicOrInstitution: profileData['clinicOrInstitution'],
          address: profileData['address'],
          city: profileData['city'],
          state: profileData['state'],
          servicesOffered: List<String>.from(profileData['servicesOffered']),
          availability: {},
          pricing: Map<String, dynamic>.from(profileData['pricing']),
          createdAt:
              DateTime.now().subtract(Duration(days: sample['daysAgo'] as int)),
          updatedAt: DateTime.now()
              .subtract(Duration(days: (sample['daysAgo'] as int) - 1)),
          isVerified:
              sample['verificationStatus'] == VerificationStatus.approved,
          verifiedAt:
              sample['verificationStatus'] == VerificationStatus.approved
                  ? DateTime.now().subtract(const Duration(days: 1))
                  : null,
        );

        // Guardar el perfil en Firestore
        await _firestore
            .collection('professional_profiles')
            .doc(profileId)
            .set(profile.toFirestore());

        // Crear la verificación
        final verification = ProfessionalVerification(
          id: 'verification_$i',
          professionalId: profileId,
          userId: userId,
          status: sample['verificationStatus'] as VerificationStatus,
          reviewerId: sample['reviewerName'] != null ? 'admin_reviewer' : null,
          reviewerName: sample['reviewerName'] as String?,
          reviewNotes: sample['reviewNotes'] as String?,
          createdAt:
              DateTime.now().subtract(Duration(days: sample['daysAgo'] as int)),
          updatedAt: DateTime.now()
              .subtract(Duration(days: (sample['daysAgo'] as int) - 1)),
          reviewedAt: sample['reviewerName'] != null
              ? DateTime.now()
                  .subtract(Duration(days: (sample['daysAgo'] as int) - 1))
              : null,
          documentsUploaded:
              List<String>.from(sample['documentsUploaded'] as List),
          verificationData: {
            'sample_data': true,
            'created_automatically': true,
          },
          reviewAttempts: sample['reviewerName'] != null ? 1 : 0,
        );

        // Guardar la verificación en Firestore
        await _firestore
            .collection('professional_verifications')
            .doc('verification_$i')
            .set(verification.toFirestore());

        print(
            '✅ Profesional creado: ${profile.fullName} - Estado: ${verification.status.displayName}');
      }

      print('🎉 Datos de ejemplo creados exitosamente!');
      print('Total de profesionales: ${sampleProfessionals.length}');

      // Mostrar resumen por estado
      final statusCount = <VerificationStatus, int>{};
      for (var sample in sampleProfessionals) {
        final status = sample['verificationStatus'] as VerificationStatus;
        statusCount[status] = (statusCount[status] ?? 0) + 1;
      }

      print('\n📊 Resumen por estado:');
      for (var entry in statusCount.entries) {
        print('${entry.key.icon} ${entry.key.displayName}: ${entry.value}');
      }
    } catch (e) {
      print('❌ Error creando datos de ejemplo: $e');
    }
  }

  /// Limpiar datos de ejemplo
  static Future<void> clearSampleData() async {
    try {
      print('Limpiando datos de ejemplo...');

      // Eliminar perfiles de ejemplo
      final profilesSnapshot = await _firestore
          .collection('professional_profiles')
          .where('userId', whereIn: [
        'sample_user_0',
        'sample_user_1',
        'sample_user_2',
        'sample_user_3',
        'sample_user_4'
      ]).get();

      for (var doc in profilesSnapshot.docs) {
        await doc.reference.delete();
      }

      // Eliminar verificaciones de ejemplo
      final verificationsSnapshot = await _firestore
          .collection('professional_verifications')
          .where('verificationData.sample_data', isEqualTo: true)
          .get();

      for (var doc in verificationsSnapshot.docs) {
        await doc.reference.delete();
      }

      print('✅ Datos de ejemplo eliminados');
    } catch (e) {
      print('❌ Error eliminando datos de ejemplo: $e');
    }
  }
}

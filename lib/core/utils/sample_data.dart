import '../models/appointment.dart';

class SampleData {
  // Datos de muestra para el dashboard profesional
  static Appointment getSampleNextAppointment() {
    return Appointment(
      id: 'sample_appointment',
      professionalId: 'current_user',
      parentId: 'parent_123',
      childId: 'child_456',
      childName: 'Sofia García',
      parentName: 'María García',
      parentPhone: '+591 70123456',
      parentEmail: 'maria.garcia@email.com',
      scheduledDate: DateTime.now().add(const Duration(days: 1)),
      startTime: DateTime.now().add(const Duration(days: 1, hours: 10)),
      endTime: DateTime.now().add(const Duration(days: 1, hours: 11)),
      type: AppointmentType.therapy,
      status: AppointmentStatus.confirmed,
      notes: 'Seguimiento de terapia de lenguaje',
      isVirtual: true,
      meetingLink: 'https://meet.google.com/sample-link',
      fee: 75.0,
      paymentStatus: PaymentStatus.paid,
      paidAmount: 75.0,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    );
  }

  static Map<String, dynamic> getSampleAppointmentStats() {
    return {
      'total': 68,
      'thisMonth': 12,
      'completed': 58,
      'pending': 3,
    };
  }

  // Método para verificar si estamos en modo demo/desarrollo
  static bool isDemoMode() {
    return true; // Cambiar a false en producción
  }

  // Datos de muestra para profesionales sin citas próximas
  static Appointment? getSampleNextAppointmentNull() {
    return null; // Simula no tener citas próximas
  }

  static Map<String, dynamic> getSampleEmptyAppointmentStats() {
    return {
      'total': 0,
      'thisMonth': 0,
      'completed': 0,
      'pending': 0,
    };
  }

  // Para alternar entre diferentes estados de muestra
  static int _currentScenario = 0;

  static void switchScenario() {
    _currentScenario = (_currentScenario + 1) % 3;
  }

  static Appointment? getCurrentScenarioNextAppointment() {
    switch (_currentScenario) {
      case 0:
        return getSampleNextAppointment(); // Profesional activo
      case 1:
        return null; // Sin citas próximas
      case 2:
        return getSampleNextAppointment().copyWith(
          scheduledDate: DateTime.now().add(const Duration(hours: 2)),
          startTime: DateTime.now().add(const Duration(hours: 2)),
          endTime: DateTime.now().add(const Duration(hours: 3)),
          childName: 'Diego Morales',
          isVirtual: false,
          location: 'Consultorio 203, Centro Médico',
        ); // Cita hoy, presencial
      default:
        return getSampleNextAppointment();
    }
  }

  static Map<String, dynamic> getCurrentScenarioAppointmentStats() {
    switch (_currentScenario) {
      case 0:
        return getSampleAppointmentStats(); // Profesional establecido
      case 1:
        return getSampleEmptyAppointmentStats(); // Profesional nuevo
      case 2:
        return {
          'total': 145,
          'thisMonth': 25,
          'completed': 132,
          'pending': 8,
        }; // Profesional muy activo
      default:
        return getSampleAppointmentStats();
    }
  }
}

// Extensión para crear copias de objetos con modificaciones
extension AppointmentCopyWith on Appointment {
  Appointment copyWith({
    String? id,
    String? professionalId,
    String? parentId,
    String? childId,
    String? childName,
    String? parentName,
    String? parentPhone,
    String? parentEmail,
    DateTime? scheduledDate,
    DateTime? startTime,
    DateTime? endTime,
    AppointmentType? type,
    AppointmentStatus? status,
    String? notes,
    String? location,
    bool? isVirtual,
    String? meetingLink,
    String? meetingPassword,
    double? fee,
    PaymentStatus? paymentStatus,
    double? paidAmount,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? confirmedAt,
    DateTime? cancelledAt,
    String? cancellationReason,
    String? rescheduleReason,
    DateTime? originalDate,
    Map<String, dynamic>? metadata,
  }) {
    return Appointment(
      id: id ?? this.id,
      professionalId: professionalId ?? this.professionalId,
      parentId: parentId ?? this.parentId,
      childId: childId ?? this.childId,
      childName: childName ?? this.childName,
      parentName: parentName ?? this.parentName,
      parentPhone: parentPhone ?? this.parentPhone,
      parentEmail: parentEmail ?? this.parentEmail,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      type: type ?? this.type,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      location: location ?? this.location,
      isVirtual: isVirtual ?? this.isVirtual,
      meetingLink: meetingLink ?? this.meetingLink,
      meetingPassword: meetingPassword ?? this.meetingPassword,
      fee: fee ?? this.fee,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paidAmount: paidAmount ?? this.paidAmount,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      rescheduleReason: rescheduleReason ?? this.rescheduleReason,
      originalDate: originalDate ?? this.originalDate,
      metadata: metadata ?? this.metadata,
    );
  }
}

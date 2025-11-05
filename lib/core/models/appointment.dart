import 'package:cloud_firestore/cloud_firestore.dart';

enum AppointmentStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
  noShow,
  rescheduled,
}

enum AppointmentType {
  consultation,
  evaluation,
  therapy,
  followUp,
  group,
  online,
}

enum PaymentStatus {
  pending,
  paid,
  partiallyPaid,
  overdue,
  refunded,
}

class Appointment {
  final String id;
  final String professionalId;
  final String parentId;
  final String childId;
  final String childName;
  final String parentName;
  final String parentPhone;
  final String parentEmail;
  final DateTime scheduledDate;
  final DateTime startTime;
  final DateTime endTime;
  final AppointmentType type;
  final AppointmentStatus status;
  final String? notes;
  final String? location;
  final bool isVirtual;
  final String? meetingLink;
  final String? meetingPassword;
  final double fee;
  final PaymentStatus paymentStatus;
  final double paidAmount;
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? confirmedAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;
  final String? rescheduleReason;
  final DateTime? originalDate;
  final Map<String, dynamic>? metadata;

  Appointment({
    required this.id,
    required this.professionalId,
    required this.parentId,
    required this.childId,
    required this.childName,
    required this.parentName,
    required this.parentPhone,
    required this.parentEmail,
    required this.scheduledDate,
    required this.startTime,
    required this.endTime,
    required this.type,
    required this.status,
    this.notes,
    this.location,
    required this.isVirtual,
    this.meetingLink,
    this.meetingPassword,
    required this.fee,
    this.paymentStatus = PaymentStatus.pending,
    this.paidAmount = 0.0,
    required this.createdAt,
    this.completedAt,
    this.confirmedAt,
    this.cancelledAt,
    this.cancellationReason,
    this.rescheduleReason,
    this.originalDate,
    this.metadata,
  });

  factory Appointment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Appointment(
      id: doc.id,
      professionalId: data['professionalId'] ?? '',
      parentId: data['parentId'] ?? '',
      childId: data['childId'] ?? '',
      childName: data['childName'] ?? '',
      parentName: data['parentName'] ?? '',
      parentPhone: data['parentPhone'] ?? '',
      parentEmail: data['parentEmail'] ?? '',
      scheduledDate: (data['scheduledDate'] as Timestamp).toDate(),
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      type: AppointmentType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => AppointmentType.consultation,
      ),
      status: AppointmentStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => AppointmentStatus.pending,
      ),
      notes: data['notes'],
      location: data['location'],
      isVirtual: data['isVirtual'] ?? false,
      meetingLink: data['meetingLink'],
      meetingPassword: data['meetingPassword'],
      fee: (data['fee'] ?? 0.0).toDouble(),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.name == data['paymentStatus'],
        orElse: () => PaymentStatus.pending,
      ),
      paidAmount: (data['paidAmount'] ?? 0.0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      confirmedAt: data['confirmedAt'] != null
          ? (data['confirmedAt'] as Timestamp).toDate()
          : null,
      cancelledAt: data['cancelledAt'] != null
          ? (data['cancelledAt'] as Timestamp).toDate()
          : null,
      cancellationReason: data['cancellationReason'],
      rescheduleReason: data['rescheduleReason'],
      originalDate: data['originalDate'] != null
          ? (data['originalDate'] as Timestamp).toDate()
          : null,
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'professionalId': professionalId,
      'parentId': parentId,
      'childId': childId,
      'childName': childName,
      'parentName': parentName,
      'parentPhone': parentPhone,
      'parentEmail': parentEmail,
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'type': type.name,
      'status': status.name,
      'notes': notes,
      'location': location,
      'isVirtual': isVirtual,
      'meetingLink': meetingLink,
      'meetingPassword': meetingPassword,
      'fee': fee,
      'paymentStatus': paymentStatus.name,
      'paidAmount': paidAmount,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'confirmedAt':
          confirmedAt != null ? Timestamp.fromDate(confirmedAt!) : null,
      'cancelledAt':
          cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
      'cancellationReason': cancellationReason,
      'rescheduleReason': rescheduleReason,
      'originalDate':
          originalDate != null ? Timestamp.fromDate(originalDate!) : null,
      'metadata': metadata,
    };
  }

  // Getters útiles
  bool get isToday {
    final now = DateTime.now();
    return scheduledDate.year == now.year &&
        scheduledDate.month == now.month &&
        scheduledDate.day == now.day;
  }

  bool get isUpcoming {
    return scheduledDate.isAfter(DateTime.now()) &&
        (status == AppointmentStatus.pending ||
            status == AppointmentStatus.confirmed);
  }

  bool get isPast {
    return scheduledDate.isBefore(DateTime.now());
  }

  Duration get duration {
    return endTime.difference(startTime);
  }

  String get statusDisplayName {
    switch (status) {
      case AppointmentStatus.pending:
        return 'Pendiente';
      case AppointmentStatus.confirmed:
        return 'Confirmada';
      case AppointmentStatus.inProgress:
        return 'En Progreso';
      case AppointmentStatus.completed:
        return 'Completada';
      case AppointmentStatus.cancelled:
        return 'Cancelada';
      case AppointmentStatus.noShow:
        return 'No Asistió';
      case AppointmentStatus.rescheduled:
        return 'Reagendada';
    }
  }

  String get typeDisplayName {
    switch (type) {
      case AppointmentType.consultation:
        return 'Consulta';
      case AppointmentType.evaluation:
        return 'Evaluación';
      case AppointmentType.therapy:
        return 'Terapia';
      case AppointmentType.followUp:
        return 'Seguimiento';
      case AppointmentType.group:
        return 'Grupal';
      case AppointmentType.online:
        return 'Virtual';
    }
  }

  // Getters adicionales para el sistema de citas
  bool get isPending => status == AppointmentStatus.pending;
  bool get isConfirmed => status == AppointmentStatus.confirmed;
  bool get isCompleted => status == AppointmentStatus.completed;
  bool get isCancelled => status == AppointmentStatus.cancelled;
  bool get isPastDue =>
      scheduledDate.isBefore(DateTime.now()) && !isCompleted && !isCancelled;

  String get formattedPrice => '${fee.toStringAsFixed(0)} BOB';
  String get paymentStatusText =>
      '${paidAmount.toStringAsFixed(0)}/${fee.toStringAsFixed(0)} BOB';

  double get paymentProgress =>
      fee > 0 ? (paidAmount / fee).clamp(0.0, 1.0) : 0.0;
  bool get isFullyPaid => paymentStatus == PaymentStatus.paid;
  bool get isOverdue => paymentStatus == PaymentStatus.overdue;

  String get timeUntilAppointment {
    final now = DateTime.now();
    final difference = scheduledDate.difference(now);

    if (difference.isNegative) return 'Pasado';
    if (difference.inDays > 0) return 'En ${difference.inDays} días';
    if (difference.inHours > 0) return 'En ${difference.inHours} horas';
    if (difference.inMinutes > 0) return 'En ${difference.inMinutes} minutos';
    return 'Ahora';
  }

  String get paymentStatusDisplayName {
    switch (paymentStatus) {
      case PaymentStatus.pending:
        return 'Pendiente';
      case PaymentStatus.paid:
        return 'Pagado';
      case PaymentStatus.partiallyPaid:
        return 'Pago Parcial';
      case PaymentStatus.overdue:
        return 'Vencido';
      case PaymentStatus.refunded:
        return 'Reembolsado';
    }
  }
}

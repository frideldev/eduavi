import 'package:cloud_firestore/cloud_firestore.dart';

enum PaymentStatus {
  pending,
  processing,
  completed,
  failed,
  refunded,
  cancelled,
}

enum PaymentType {
  appointment,
  subscription,
  evaluation,
  package,
  tip,
}

enum PaymentMethod {
  creditCard,
  debitCard,
  paypal,
  bankTransfer,
  cash,
  other,
}

class Payment {
  final String id;
  final String professionalId;
  final String parentId;
  final String? appointmentId;
  final PaymentType type;
  final PaymentStatus status;
  final PaymentMethod method;
  final double amount;
  final double platformFee;
  final double netAmount;
  final String currency;
  final String description;
  final DateTime createdAt;
  final DateTime? processedAt;
  final String? transactionId;
  final String? paymentGateway;
  final Map<String, dynamic>? metadata;
  final String? failureReason;

  Payment({
    required this.id,
    required this.professionalId,
    required this.parentId,
    this.appointmentId,
    required this.type,
    required this.status,
    required this.method,
    required this.amount,
    required this.platformFee,
    required this.netAmount,
    required this.currency,
    required this.description,
    required this.createdAt,
    this.processedAt,
    this.transactionId,
    this.paymentGateway,
    this.metadata,
    this.failureReason,
  });

  factory Payment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Payment(
      id: doc.id,
      professionalId: data['professionalId'] ?? '',
      parentId: data['parentId'] ?? '',
      appointmentId: data['appointmentId'],
      type: PaymentType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => PaymentType.appointment,
      ),
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => PaymentStatus.pending,
      ),
      method: PaymentMethod.values.firstWhere(
        (e) => e.name == data['method'],
        orElse: () => PaymentMethod.creditCard,
      ),
      amount: (data['amount'] ?? 0.0).toDouble(),
      platformFee: (data['platformFee'] ?? 0.0).toDouble(),
      netAmount: (data['netAmount'] ?? 0.0).toDouble(),
      currency: data['currency'] ?? 'USD',
      description: data['description'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      processedAt: data['processedAt'] != null
          ? (data['processedAt'] as Timestamp).toDate()
          : null,
      transactionId: data['transactionId'],
      paymentGateway: data['paymentGateway'],
      metadata: data['metadata'],
      failureReason: data['failureReason'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'professionalId': professionalId,
      'parentId': parentId,
      'appointmentId': appointmentId,
      'type': type.name,
      'status': status.name,
      'method': method.name,
      'amount': amount,
      'platformFee': platformFee,
      'netAmount': netAmount,
      'currency': currency,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
      'processedAt':
          processedAt != null ? Timestamp.fromDate(processedAt!) : null,
      'transactionId': transactionId,
      'paymentGateway': paymentGateway,
      'metadata': metadata,
      'failureReason': failureReason,
    };
  }

  // Getters útiles
  bool get isCompleted => status == PaymentStatus.completed;
  bool get isPending => status == PaymentStatus.pending;
  bool get isFailed => status == PaymentStatus.failed;
  bool get isRefunded => status == PaymentStatus.refunded;

  String get statusDisplayName {
    switch (status) {
      case PaymentStatus.pending:
        return 'Pendiente';
      case PaymentStatus.processing:
        return 'Procesando';
      case PaymentStatus.completed:
        return 'Completado';
      case PaymentStatus.failed:
        return 'Fallido';
      case PaymentStatus.refunded:
        return 'Reembolsado';
      case PaymentStatus.cancelled:
        return 'Cancelado';
    }
  }

  String get typeDisplayName {
    switch (type) {
      case PaymentType.appointment:
        return 'Cita';
      case PaymentType.subscription:
        return 'Suscripción';
      case PaymentType.evaluation:
        return 'Evaluación';
      case PaymentType.package:
        return 'Paquete';
      case PaymentType.tip:
        return 'Propina';
    }
  }

  String get methodDisplayName {
    switch (method) {
      case PaymentMethod.creditCard:
        return 'Tarjeta de Crédito';
      case PaymentMethod.debitCard:
        return 'Tarjeta de Débito';
      case PaymentMethod.paypal:
        return 'PayPal';
      case PaymentMethod.bankTransfer:
        return 'Transferencia Bancaria';
      case PaymentMethod.cash:
        return 'Efectivo';
      case PaymentMethod.other:
        return 'Otro';
    }
  }
}

// Clase para estadísticas de pagos
class PaymentSummary {
  final double totalEarnings;
  final double thisMonthEarnings;
  final double pendingPayments;
  final int totalTransactions;
  final int thisMonthTransactions;
  final List<Payment> recentPayments;

  PaymentSummary({
    required this.totalEarnings,
    required this.thisMonthEarnings,
    required this.pendingPayments,
    required this.totalTransactions,
    required this.thisMonthTransactions,
    required this.recentPayments,
  });
}

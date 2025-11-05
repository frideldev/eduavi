import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/payment.dart';

class PaymentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream de pagos del profesional actual
  Stream<List<Payment>> getProfessionalPayments({
    String? professionalId,
    PaymentStatus? status,
    int limit = 50,
  }) {
    final userId = professionalId ?? _auth.currentUser?.uid;
    if (userId == null) return Stream.value([]);

    Query query = _firestore
        .collection('payments')
        .where('professionalId', isEqualTo: userId);

    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    return query
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Payment.fromFirestore(doc)).toList());
  }

  // Obtener resumen de pagos
  Future<PaymentSummary> getPaymentSummary({String? professionalId}) async {
    final userId = professionalId ?? _auth.currentUser?.uid;
    if (userId == null) {
      return PaymentSummary(
        totalEarnings: 0,
        thisMonthEarnings: 0,
        pendingPayments: 0,
        totalTransactions: 0,
        thisMonthTransactions: 0,
        recentPayments: [],
      );
    }

    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);

      // Obtener todos los pagos del profesional
      final allPaymentsQuery = await _firestore
          .collection('payments')
          .where('professionalId', isEqualTo: userId)
          .get();

      final allPayments = allPaymentsQuery.docs
          .map((doc) => Payment.fromFirestore(doc))
          .toList();

      // Calcular totales
      double totalEarnings = 0;
      double thisMonthEarnings = 0;
      double pendingPayments = 0;
      int totalTransactions = 0;
      int thisMonthTransactions = 0;

      for (final payment in allPayments) {
        if (payment.status == PaymentStatus.completed) {
          totalEarnings += payment.netAmount;
          totalTransactions++;

          if (payment.processedAt != null &&
              payment.processedAt!.isAfter(startOfMonth)) {
            thisMonthEarnings += payment.netAmount;
            thisMonthTransactions++;
          }
        } else if (payment.status == PaymentStatus.pending ||
            payment.status == PaymentStatus.processing) {
          pendingPayments += payment.netAmount;
        }
      }

      // Obtener pagos recientes (últimos 10)
      final recentPayments = allPayments
          .where((p) => p.status == PaymentStatus.completed)
          .take(10)
          .toList();

      return PaymentSummary(
        totalEarnings: totalEarnings,
        thisMonthEarnings: thisMonthEarnings,
        pendingPayments: pendingPayments,
        totalTransactions: totalTransactions,
        thisMonthTransactions: thisMonthTransactions,
        recentPayments: recentPayments,
      );
    } catch (e) {
      print('Error obteniendo resumen de pagos: $e');
      return PaymentSummary(
        totalEarnings: 0,
        thisMonthEarnings: 0,
        pendingPayments: 0,
        totalTransactions: 0,
        thisMonthTransactions: 0,
        recentPayments: [],
      );
    }
  }

  // Crear nuevo pago
  Future<String?> createPayment(Payment payment) async {
    try {
      final docRef =
          await _firestore.collection('payments').add(payment.toMap());
      return docRef.id;
    } catch (e) {
      print('Error creando pago: $e');
      return null;
    }
  }

  // Actualizar estado de pago
  Future<bool> updatePaymentStatus(
    String paymentId,
    PaymentStatus status, {
    String? transactionId,
    String? failureReason,
  }) async {
    try {
      final updates = <String, dynamic>{
        'status': status.name,
      };

      if (status == PaymentStatus.completed) {
        updates['processedAt'] = Timestamp.now();
      }

      if (transactionId != null) {
        updates['transactionId'] = transactionId;
      }

      if (failureReason != null) {
        updates['failureReason'] = failureReason;
      }

      await _firestore.collection('payments').doc(paymentId).update(updates);

      return true;
    } catch (e) {
      print('Error actualizando estado de pago: $e');
      return false;
    }
  }

  // Obtener pagos por período
  Future<List<Payment>> getPaymentsByPeriod({
    String? professionalId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final userId = professionalId ?? _auth.currentUser?.uid;
    if (userId == null) return [];

    try {
      final querySnapshot = await _firestore
          .collection('payments')
          .where('professionalId', isEqualTo: userId)
          .where('createdAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Payment.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error obteniendo pagos por período: $e');
      return [];
    }
  }

  // Obtener estadísticas de ingresos mensuales (últimos 6 meses)
  Future<List<Map<String, dynamic>>> getMonthlyEarnings(
      {String? professionalId}) async {
    final userId = professionalId ?? _auth.currentUser?.uid;
    if (userId == null) return [];

    try {
      final now = DateTime.now();
      final sixMonthsAgo = DateTime(now.year, now.month - 6, 1);

      final querySnapshot = await _firestore
          .collection('payments')
          .where('professionalId', isEqualTo: userId)
          .where('status', isEqualTo: PaymentStatus.completed.name)
          .where('processedAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(sixMonthsAgo))
          .orderBy('processedAt', descending: false)
          .get();

      final payments =
          querySnapshot.docs.map((doc) => Payment.fromFirestore(doc)).toList();

      // Agrupar por mes
      final monthlyData = <String, double>{};

      for (final payment in payments) {
        if (payment.processedAt != null) {
          final monthKey =
              '${payment.processedAt!.year}-${payment.processedAt!.month.toString().padLeft(2, '0')}';
          monthlyData[monthKey] =
              (monthlyData[monthKey] ?? 0) + payment.netAmount;
        }
      }

      // Convertir a lista ordenada
      final result = monthlyData.entries
          .map((entry) => {
                'month': entry.key,
                'earnings': entry.value,
              })
          .toList();

      result.sort(
          (a, b) => (a['month'] as String).compareTo(b['month'] as String));
      return result;
    } catch (e) {
      print('Error obteniendo ingresos mensuales: $e');
      return [];
    }
  }

  // Obtener pago por ID de cita
  Future<Payment?> getPaymentByAppointmentId(String appointmentId) async {
    try {
      final querySnapshot = await _firestore
          .collection('payments')
          .where('appointmentId', isEqualTo: appointmentId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return Payment.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('Error obteniendo pago por ID de cita: $e');
      return null;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/models/professional_profile.dart';
import '../../core/models/appointment.dart';
import '../../core/services/appointment_service.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/colors.dart';
import '../../core/config/app_config.dart';
import 'widgets/payment_confirmation_bottom_sheet.dart';
import 'package:intl/intl.dart';

enum PaymentMethod {
  qr,
  whatsapp,
}

class BookingPaymentScreen extends StatefulWidget {
  final ProfessionalProfile professional;
  final String selectedTime;
  final String modality;
  final double price;

  const BookingPaymentScreen({
    super.key,
    required this.professional,
    required this.selectedTime,
    required this.modality,
    required this.price,
  });

  @override
  State<BookingPaymentScreen> createState() => _BookingPaymentScreenState();
}

class _BookingPaymentScreenState extends State<BookingPaymentScreen>
    with SingleTickerProviderStateMixin {
  PaymentMethod _selectedMethod = PaymentMethod.qr;
  bool _isProcessing = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedMethod = _tabController.index == 0
            ? PaymentMethod.qr
            : PaymentMethod.whatsapp;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Generar datos QR (formato simple, se puede mejorar con QR bancario real)
  String _generateQRData() {
    return '''
${AppConfig.appFullName}
Confirmación de Pago
----------------------------
Especialista: ${widget.professional.fullName}
Monto: ${AppConfig.formatPrice(widget.price)}
Fecha/Hora: ${widget.selectedTime}
Modalidad: ${widget.modality}
----------------------------
Cuenta: ${AppConfig.paymentAccountNumber}
Banco: ${AppConfig.paymentBankName}
Titular: ${AppConfig.paymentAccountName}
----------------------------
Referencia: ${AppConfig.generateReferenceCode()}
''';
  }

  Future<void> _confirmWhatsAppPayment() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;

    if (user == null) {
      _showErrorDialog('Error', 'Usuario no autenticado');
      return;
    }

    // Generar código de referencia único para la reserva
    final referenceCode = AppConfig.generateReferenceCode();

    final message = '''
¡Hola! Deseo realizar el pago de mi cita en ${AppConfig.appName} 🏥

📋 *Código de Reserva*
$referenceCode

📅 *Detalles de la Cita*
Especialista: ${widget.professional.fullName}
Especialidad: ${widget.professional.specialization}
Fecha/Hora: ${widget.selectedTime}
Modalidad: ${widget.modality}

💰 *Información de Pago*
Monto Total: ${AppConfig.formatPrice(widget.price)}

👤 *Mis Datos*
Nombre: ${user.displayName ?? user.email}
${user.phoneNumber != null ? 'Teléfono: ${user.phoneNumber}' : ''}

¿Cómo puedo realizar el pago? (Efectivo/Transferencia/QR)
''';

    final whatsappUrl = AppConfig.getWhatsAppUrl(message);

    try {
      final uri = Uri.parse(whatsappUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);

        // Crear la cita con estado pendiente
        if (mounted) {
          await _createAppointment(PaymentMethod.whatsapp);
        }
      } else {
        if (mounted) {
          _showErrorDialog('Error',
              'No se pudo abrir WhatsApp. Por favor verifica que esté instalado.');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error', 'Error al abrir WhatsApp: $e');
      }
    }
  }

  Future<void> _confirmQRPayment() async {
    // Mostrar bottom sheet para confirmación de pago mejorada
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PaymentConfirmationBottomSheet(
        amount: widget.price,
        onConfirm: (transactionCode, receiptImageUrl) async {
          Navigator.pop(context); // Cerrar bottom sheet
          await _createAppointment(
            PaymentMethod.qr,
            transactionCode: transactionCode,
            receiptUrl: receiptImageUrl,
          );
        },
      ),
    );
  }

  Future<void> _createAppointment(
    PaymentMethod method, {
    String? transactionCode,
    String? receiptUrl,
  }) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;

      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      final appointmentService = AppointmentService();

      // Parsear fecha y hora del selectedTime (formato: "Hoy - 09:00")
      final dateTimeParts = widget.selectedTime.split(' - ');
      final datePart = dateTimeParts[0]; // "Hoy", "Mañana", o fecha específica
      final timePart =
          dateTimeParts.length > 1 ? dateTimeParts[1] : "09:00";

      // Determinar fecha base
      DateTime scheduledDate = DateTime.now();
      if (datePart == 'Mañana') {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      } else if (datePart != 'Hoy') {
        // Si es una fecha específica, intentar parsearla
        try {
          scheduledDate = DateFormat('dd/MM/yyyy').parse(datePart);
        } catch (e) {
          // Si no se puede parsear, usar hoy
          scheduledDate = DateTime.now();
        }
      }

      // Parsear hora
      final timeComponents = timePart.split(':');
      final hour = int.tryParse(timeComponents[0]) ?? 9;
      final minute = int.tryParse(timeComponents[1]) ?? 0;

      final startTime = DateTime(
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
        hour,
        minute,
      );

      final endTime = startTime.add(const Duration(hours: 1));

      // Crear objeto Appointment
      final appointment = Appointment(
        id: '', // Se genera automáticamente en Firestore
        professionalId: widget.professional.id,
        parentId: user.uid,
        childId: user.uid, // Temporalmente el mismo, debería ser del hijo
        childName: user.displayName ?? 'Sin nombre',
        parentName: user.displayName ?? 'Sin nombre',
        parentPhone: user.phoneNumber ?? '',
        parentEmail: user.email ?? '',
        scheduledDate: scheduledDate,
        startTime: startTime,
        endTime: endTime,
        type: AppointmentType.consultation,
        status: AppointmentStatus.pending,
        notes: 'Cita reservada vía ${widget.modality}',
        location:
            widget.modality == 'Virtual' ? 'En línea' : 'Consultorio físico',
        isVirtual: widget.modality == 'Virtual',
        fee: widget.price,
        paymentStatus: PaymentStatus.pending,
        paidAmount: 0.0,
        createdAt: DateTime.now(),
        metadata: {
          'paymentMethod': method.name,
          'bookingSource': 'mobile_app',
          'modality': widget.modality,
          if (transactionCode != null) 'transactionCode': transactionCode,
          if (receiptUrl != null) 'receiptUrl': receiptUrl,
          'referenceCode': AppConfig.generateReferenceCode(),
        },
      );

      // Guardar en Firestore
      final appointmentId = await appointmentService.createAppointment(appointment);

      if (appointmentId != null && mounted) {
        // Mostrar éxito y volver
        _showSuccessDialog();
      } else {
        throw Exception('No se pudo crear la cita');
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error', 'No se pudo crear la cita: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: EduaviColors.success, size: 32),
            const SizedBox(width: 12),
            const Text('¡Cita Reservada!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tu cita ha sido registrada exitosamente.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(
              _selectedMethod == PaymentMethod.whatsapp
                  ? 'Nuestro equipo de atención al cliente confirmará tu cita una vez verifique el pago vía WhatsApp.'
                  : 'Tu cita será confirmada una vez verifiquemos la transferencia bancaria.',
              style: TextStyle(color: Colors.grey[700], height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: EduaviColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detalles de tu cita:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: EduaviColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow('Especialista',
                      widget.professional.fullName),
                  _buildDetailRow('Fecha/Hora', widget.selectedTime),
                  _buildDetailRow('Modalidad', widget.modality),
                  _buildDetailRow('Monto',
                      '${widget.price.toStringAsFixed(2)} BOB'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Cerrar diálogo
              Navigator.pop(context); // Volver a pantalla de reserva
              Navigator.pop(context); // Volver a pantalla anterior
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: EduaviColors.primary,
              minimumSize: const Size(double.infinity, 48),
            ),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.black54),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmación de Pago'),
        backgroundColor: EduaviColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Resumen de la cita
          _buildAppointmentSummary(),

          // Selector de método de pago
          _buildPaymentMethodSelector(),

          // Contenido del método seleccionado
          Expanded(
            child: _selectedMethod == PaymentMethod.qr
                ? _buildQRContent()
                : _buildWhatsAppContent(),
          ),

          // Botón de confirmación
          _buildConfirmButton(),
        ],
      ),
    );
  }

  Widget _buildAppointmentSummary() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: EduaviColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EduaviColors.primary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen de la Cita',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: EduaviColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          _buildSummaryRow(
              Icons.person, 'Especialista', widget.professional.fullName),
          _buildSummaryRow(Icons.access_time, 'Fecha/Hora', widget.selectedTime),
          _buildSummaryRow(Icons.location_on, 'Modalidad', widget.modality),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total a pagar:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${widget.price.toStringAsFixed(2)} BOB',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: EduaviColors.primary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: EduaviColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.black54,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        tabs: const [
          Tab(
            icon: Icon(Icons.qr_code_2, size: 24),
            text: 'QR Directo',
            height: 70,
          ),
          Tab(
            icon: Icon(Icons.support_agent, size: 24),
            text: 'Atención al Cliente',
            height: 70,
          ),
        ],
      ),
    );
  }

  Widget _buildQRContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Text(
            'Escanea el código QR para realizar el pago',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: QrImageView(
              data: _generateQRData(),
              version: QrVersions.auto,
              size: 250.0,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  'Datos de la cuenta',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: EduaviColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                _buildAccountDetail('Banco', AppConfig.paymentBankName),
                _buildAccountDetail('Titular', AppConfig.paymentAccountName),
                _buildAccountDetail('Cuenta', AppConfig.paymentAccountNumber),
                _buildAccountDetail(
                    'Monto', AppConfig.formatPrice(widget.price)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.amber[800]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Una vez realizado el pago, presiona "Confirmar Pago" para notificar al especialista.',
                    style: TextStyle(color: Colors.amber[900], fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhatsAppContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF25D366).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chat,
              size: 80,
              color: const Color(0xFF25D366),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Pago con Atención al Cliente',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: EduaviColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user, 
                  color: EduaviColors.primary, 
                  size: 18
                ),
                const SizedBox(width: 6),
                Text(
                  'Contacto Oficial EDUAVI',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: EduaviColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Contacta a nuestro equipo de atención al cliente para coordinar tu pago de forma segura.',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[700],
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green[50]!,
                  Colors.green[100]!.withOpacity(0.3),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF25D366), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF25D366),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.info_outline,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Proceso de Pago',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildWhatsAppStep(
                    '1', 'Se abrirá WhatsApp de EDUAVI'),
                _buildWhatsAppStep(
                    '2', 'Recibirás tu código de reserva único'),
                _buildWhatsAppStep(
                    '3', 'Coordina tu pago: Efectivo, Transferencia o QR'),
                _buildWhatsAppStep(
                    '4', 'Te guiaremos en cada paso del proceso'),
                _buildWhatsAppStep(
                    '5', 'Confirmaremos tu cita una vez verificado el pago'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange[300]!),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.payment, color: Colors.orange[700], size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Opciones de Pago Disponibles',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[900],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildPaymentOption(Icons.account_balance, 'Transferencia Bancaria'),
                _buildPaymentOption(Icons.qr_code_scanner, 'Código QR Bancario'),
                _buildPaymentOption(Icons.money, 'Pago en Efectivo (en oficina)'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: EduaviColors.primary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, color: EduaviColors.primary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: EduaviColors.primary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Estado de tu cita: ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: 'Pendiente hasta que nuestro equipo confirme tu pago.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange[700], size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[800],
              ),
            ),
          ),
          Icon(Icons.check_circle, color: Colors.green[600], size: 18),
        ],
      ),
    );
  }

  Widget _buildWhatsAppStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF25D366),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isProcessing
                ? null
                : (_selectedMethod == PaymentMethod.qr
                    ? _confirmQRPayment
                    : _confirmWhatsAppPayment),
            style: ElevatedButton.styleFrom(
              backgroundColor: _selectedMethod == PaymentMethod.whatsapp
                  ? const Color(0xFF25D366)
                  : EduaviColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isProcessing
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _selectedMethod == PaymentMethod.whatsapp
                            ? Icons.support_agent
                            : Icons.check_circle,
                        color: Colors.white,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          _selectedMethod == PaymentMethod.whatsapp
                              ? 'Contactar Atención al Cliente'
                              : 'Confirmar Pago QR',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

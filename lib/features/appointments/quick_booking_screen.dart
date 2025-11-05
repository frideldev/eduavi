import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/models/professional_profile.dart';
import 'booking_payment_screen.dart';

class QuickBookingScreen extends StatefulWidget {
  final ProfessionalProfile expert;

  const QuickBookingScreen({
    super.key,
    required this.expert,
  });

  @override
  State<QuickBookingScreen> createState() => _QuickBookingScreenState();
}

class _QuickBookingScreenState extends State<QuickBookingScreen> {
  String selectedModalidad = 'Virtual';
  String? selectedTime;

  // Horarios simulados - luego conectar con Firebase
  final List<Map<String, dynamic>> availableSlots = [
    {
      'date': 'Hoy',
      'times': ['15:00', '18:00']
    },
    {
      'date': 'Mañana',
      'times': ['9:00', '11:00', '16:30']
    },
    {
      'date': 'Jueves',
      'times': ['10:00', '14:00', '17:00']
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: EduaviColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Reservar con ${widget.expert.fullName.split(' ').first}',
          style: const TextStyle(
            color: EduaviColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildExpertHeader(),
                  const SizedBox(height: 24),
                  _buildModalidadSelector(),
                  const SizedBox(height: 24),
                  _buildAvailableSlots(),
                  const SizedBox(height: 24),
                  _buildPriceInfo(),
                  const SizedBox(height: 24),
                  _buildFullProfileOption(),
                ],
              ),
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildExpertHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: EduaviColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EduaviColors.primary.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: EduaviColors.primary.withOpacity(0.1),
            child: Text(
              widget.expert.fullName.split(' ').map((e) => e[0]).take(2).join(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: EduaviColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.expert.fullName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: EduaviColors.textPrimary,
                  ),
                ),
                Text(
                  widget.expert.specialization,
                  style: const TextStyle(
                    fontSize: 14,
                    color: EduaviColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star, color: Colors.amber[600], size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.expert.rating} (${widget.expert.totalReviews} reseñas)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: EduaviColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModalidadSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '🏥 Modalidad de consulta',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: EduaviColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildModalidadOption('Virtual', Icons.videocam),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildModalidadOption('Presencial', Icons.location_on),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModalidadOption(String modalidad, IconData icon) {
    bool isSelected = selectedModalidad == modalidad;
    return GestureDetector(
      onTap: () => setState(() => selectedModalidad = modalidad),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? EduaviColors.primary.withOpacity(0.1)
              : Colors.grey.shade50,
          border: Border.all(
            color: isSelected ? EduaviColors.primary : Colors.grey.shade200,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? EduaviColors.primary
                  : EduaviColors.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              modalidad,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? EduaviColors.primary
                    : EduaviColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableSlots() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '📅 Horarios disponibles',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: EduaviColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...availableSlots.map((slot) => _buildDateSlot(slot)).toList(),
      ],
    );
  }

  Widget _buildDateSlot(Map<String, dynamic> slot) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            slot['date'],
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: EduaviColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: (slot['times'] as List<String>)
                .map((time) => _buildTimeSlot(time))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlot(String time) {
    bool isSelected = selectedTime == time;
    return GestureDetector(
      onTap: () => setState(() => selectedTime = time),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? EduaviColors.primary : Colors.white,
          border: Border.all(
            color: isSelected ? EduaviColors.primary : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          time,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : EduaviColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildPriceInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Duración de consulta',
                style: TextStyle(
                  fontSize: 12,
                  color: EduaviColors.textSecondary,
                ),
              ),
              Text(
                '60 minutos',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: EduaviColors.textPrimary,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Precio consulta',
                style: TextStyle(
                  fontSize: 12,
                  color: EduaviColors.textSecondary,
                ),
              ),
              Text(
                '\$${(widget.expert.pricing['hourlyRate'] ?? 0).toStringAsFixed(0)} USD',
                style: const TextStyle(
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

  Widget _buildFullProfileOption() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: EduaviColors.blue.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: EduaviColors.blue, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¿Necesitas más información?',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: EduaviColors.blue,
                  ),
                ),
                const Text(
                  'Ve el perfil completo con experiencia, certificaciones y más detalles',
                  style: TextStyle(
                    fontSize: 12,
                    color: EduaviColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              // TODO: Navegar a perfil completo
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Navegando a perfil completo...'),
                  backgroundColor: EduaviColors.info,
                ),
              );
            },
            child:
                Text('Ver perfil', style: TextStyle(color: EduaviColors.blue)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    bool canProceed = selectedTime != null;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selectedTime != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: EduaviColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle,
                      color: EduaviColors.success, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cita $selectedModalidad seleccionada: $selectedTime',
                      style: TextStyle(
                        color: EduaviColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: canProceed
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookingPaymentScreen(
                            professional: widget.expert,
                            selectedTime: selectedTime!,
                            modality: selectedModalidad,
                            price: selectedModalidad == 'Virtual'
                                ? 50.0
                                : 70.0,
                          ),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: EduaviColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                canProceed ? 'Continuar con Reserva' : 'Selecciona un horario',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

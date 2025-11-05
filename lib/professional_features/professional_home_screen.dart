import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/main_layout.dart';
import '../../core/services/professional_profile_service.dart';
import '../../core/services/appointment_service.dart';
import '../../core/services/payment_service.dart';
import '../../core/models/professional_profile.dart';
import '../../core/models/appointment.dart';
import '../../core/models/payment.dart';
import '../../core/utils/sample_data.dart';
import 'professional_profile_screen.dart';

class ProfessionalHomeScreen extends StatefulWidget {
  const ProfessionalHomeScreen({super.key});

  @override
  State<ProfessionalHomeScreen> createState() => _ProfessionalHomeScreenState();
}

class _ProfessionalHomeScreenState extends State<ProfessionalHomeScreen> {
  final ProfessionalProfileService _profileService =
      ProfessionalProfileService();
  final AppointmentService _appointmentService = AppointmentService();
  final PaymentService _paymentService = PaymentService();

  ProfessionalProfile? _profile;
  Appointment? _nextAppointment;
  PaymentSummary? _paymentSummary;
  Map<String, dynamic>? _appointmentStats;

  bool _isLoading = true;
  bool _hasCompleteProfile = false;

  @override
  void initState() {
    super.initState();
    _checkProfileStatus();
  }

  Future<void> _checkProfileStatus() async {
    try {
      final profile = await _profileService.getCurrentUserProfile();
      final hasCompleteProfile = _isProfileComplete(profile);

      // Si el perfil está completo, cargar datos adicionales
      if (hasCompleteProfile) {
        try {
          final nextAppointment =
              await _appointmentService.getNextAppointmentOnce();
          final paymentSummary = await _paymentService.getPaymentSummary();
          final appointmentStats =
              await _appointmentService.getAppointmentStats();

          setState(() {
            _profile = profile;
            _hasCompleteProfile = hasCompleteProfile;
            // Si no hay datos reales, usar datos de muestra para demostración
            _nextAppointment = nextAppointment ??
                SampleData.getCurrentScenarioNextAppointment();
            _paymentSummary = paymentSummary;
            _appointmentStats = appointmentStats.isNotEmpty
                ? appointmentStats
                : SampleData.getCurrentScenarioAppointmentStats();
            _isLoading = false;
          });
        } catch (e) {
          // En caso de error, usar datos de muestra
          setState(() {
            _profile = profile;
            _hasCompleteProfile = hasCompleteProfile;
            _nextAppointment = SampleData.getCurrentScenarioNextAppointment();
            _paymentSummary = null; // Será manejado por los servicios reales
            _appointmentStats = SampleData.getCurrentScenarioAppointmentStats();
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _profile = profile;
          _hasCompleteProfile = hasCompleteProfile;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  bool _isProfileComplete(ProfessionalProfile? profile) {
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

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentIndex: 0,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0F8FF), // Azul muy suave para profesional
              Color(0xFFF8FAFC), // Blanco azulado
              Colors.white,
            ],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      // Bienvenida profesional
                      _buildProfessionalWelcome(context),

                      const SizedBox(height: 24),

                      // Estado del perfil profesional (nuevo)
                      _buildProfileStatusCard(),

                      const SizedBox(height: 24),

                      // Indicador de Panel Profesional (solo si perfil completo)
                      if (_hasCompleteProfile) ...[
                        _buildProfessionalBadge(),
                        const SizedBox(height: 24),
                      ],

                      // Contenido principal
                      _hasCompleteProfile
                          ? _buildProfessionalDashboard(context)
                          : _buildOnboardingContent(),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildProfessionalWelcome(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        final userName =
            user?.displayName ?? user?.email?.split('@')[0] ?? 'Profesional';

        return SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¡Hola, $userName!',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bienvenido a tu panel profesional',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfessionalBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade600,
            Colors.blue.shade500,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.medical_services,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Panel Profesional',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStatusCard() {
    if (_hasCompleteProfile) {
      return GestureDetector(
        onTap: () => _navigateToProfile(context),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade50, Colors.green.shade100],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade600,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.verified_user,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¡Perfil Profesional Completo!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: EduaviColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _profile?.isVerified == true
                          ? 'Tu perfil está verificado y visible para padres y educadores'
                          : 'Tu perfil está en proceso de verificación',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                _profile?.isVerified == true
                    ? Icons.check_circle
                    : Icons.schedule,
                color: _profile?.isVerified == true
                    ? Colors.green.shade600
                    : Colors.orange.shade600,
                size: 20,
              ),
            ],
          ),
        ),
      );
    } else {
      return GestureDetector(
        onTap: () => _navigateToProfile(context),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.amber.shade50, Colors.amber.shade100],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.amber.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.amber.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade600,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.warning_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Completa tu Perfil Profesional',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: EduaviColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Para recibir solicitudes de padres y educadores, necesitas completar tu información profesional',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.amber.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.shade600,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildOnboardingContent() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Icono principal
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade400, Colors.blue.shade600],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.person_add_alt_1,
                  color: Colors.white,
                  size: 48,
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Configura tu Perfil Profesional',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              Text(
                'Completa tu información profesional para que padres y educadores puedan conocerte y confiar en tus servicios.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _navigateToProfile(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Completar Perfil',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Beneficios de completar el perfil
        _buildBenefitsSection(),
      ],
    );
  }

  Widget _buildBenefitsSection() {
    final benefits = [
      {
        'icon': Icons.visibility,
        'title': 'Mayor Visibilidad',
        'description': 'Aparece en búsquedas de padres y educadores',
        'color': Colors.blue.shade600,
      },
      {
        'icon': Icons.verified,
        'title': 'Credibilidad',
        'description': 'Muestra tus certificaciones y experiencia',
        'color': Colors.green.shade600,
      },
      {
        'icon': Icons.people,
        'title': 'Más Clientes',
        'description': 'Recibe solicitudes de consulta directamente',
        'color': Colors.purple.shade600,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Beneficios de completar tu perfil:',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: EduaviColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...benefits.map((benefit) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (benefit['color'] as Color).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      benefit['icon'] as IconData,
                      color: benefit['color'] as Color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          benefit['title'] as String,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: EduaviColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          benefit['description'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildProfessionalDashboard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ranking y estadísticas
        _buildRankingCard(),

        const SizedBox(height: 16),

        // Próxima cita
        _buildNextAppointmentCard(),

        const SizedBox(height: 16),

        // Resumen de pagos
        _buildPaymentSummaryCard(),

        const SizedBox(height: 24),

        // Acciones rápidas
        const Text(
          'Acciones Rápidas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: EduaviColors.textPrimary,
          ),
        ),

        const SizedBox(height: 12),

        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.3,
          children: [
            _buildQuickActionCard(
              'Mis Citas',
              Icons.calendar_today_outlined,
              Colors.blue.shade600,
              () => _showFeatureInDevelopment(context, 'Mis Citas'),
            ),
            _buildQuickActionCard(
              'Pacientes',
              Icons.people_outline,
              Colors.green.shade600,
              () => _showFeatureInDevelopment(context, 'Pacientes'),
            ),
            _buildQuickActionCard(
              'Reportes',
              Icons.analytics_outlined,
              Colors.orange.shade600,
              () => _showFeatureInDevelopment(context, 'Reportes'),
            ),
            _buildQuickActionCard(
              'Configuración',
              Icons.settings_outlined,
              Colors.grey.shade600,
              () => _showFeatureInDevelopment(context, 'Configuración'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRankingCard() {
    final profile = _profile;
    if (profile == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => _switchDemoScenario(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade600, Colors.blue.shade700],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.star,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Tu Ranking Profesional',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.touch_app,
                        color: Colors.white70,
                        size: 12,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Demo',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildRankingStat(
                    'Calificación',
                    '${profile.rating.toStringAsFixed(1)}/5.0',
                    Icons.star_outline,
                  ),
                ),
                Expanded(
                  child: _buildRankingStat(
                    'Reseñas',
                    '${profile.totalReviews}',
                    Icons.rate_review_outlined,
                  ),
                ),
                Expanded(
                  child: _buildRankingStat(
                    'Citas',
                    '${_appointmentStats?['completed'] ?? 0}',
                    Icons.check_circle_outline,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRankingStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildNextAppointmentCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.schedule,
                  color: Colors.green.shade600,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Próxima Cita',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_nextAppointment != null) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nextAppointment!.childName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: EduaviColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _nextAppointment!.typeDisplayName,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatDate(_nextAppointment!.scheduledDate),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: EduaviColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatTime(_nextAppointment!.startTime),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: _nextAppointment!.isVirtual
                    ? Colors.blue.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    _nextAppointment!.isVirtual
                        ? Icons.videocam_outlined
                        : Icons.location_on_outlined,
                    size: 16,
                    color: _nextAppointment!.isVirtual
                        ? Colors.blue.shade600
                        : Colors.orange.shade600,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _nextAppointment!.isVirtual
                        ? 'Cita Virtual'
                        : _nextAppointment!.location ?? 'Presencial',
                    style: TextStyle(
                      fontSize: 12,
                      color: _nextAppointment!.isVirtual
                          ? Colors.blue.shade600
                          : Colors.orange.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    color: Colors.grey.shade400,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No tienes citas programadas',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentSummaryCard() {
    final paymentSummary = _paymentSummary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.green.shade600,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Estado de Pagos',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () =>
                    _showFeatureInDevelopment(context, 'Ver más pagos'),
                child: const Text('Ver más'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (paymentSummary != null) ...[
            Row(
              children: [
                Expanded(
                  child: _buildPaymentStat(
                    'Este Mes',
                    '\$${paymentSummary.thisMonthEarnings.toStringAsFixed(0)}',
                    Colors.green.shade600,
                    Icons.trending_up,
                  ),
                ),
                Expanded(
                  child: _buildPaymentStat(
                    'Total',
                    '\$${paymentSummary.totalEarnings.toStringAsFixed(0)}',
                    Colors.blue.shade600,
                    Icons.account_balance,
                  ),
                ),
              ],
            ),
            if (paymentSummary.pendingPayments > 0) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      color: Colors.orange.shade600,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Pagos pendientes: \$${paymentSummary.pendingPayments.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'No hay información de pagos disponible',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentStat(
      String label, String amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Hoy';
    } else if (dateOnly == tomorrow) {
      return 'Mañana';
    } else {
      const months = [
        'Ene',
        'Feb',
        'Mar',
        'Abr',
        'May',
        'Jun',
        'Jul',
        'Ago',
        'Sep',
        'Oct',
        'Nov',
        'Dic'
      ];
      return '${date.day} ${months[date.month - 1]}';
    }
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final ampm = hour < 12 ? 'AM' : 'PM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $ampm';
  }

  // Método para cambiar entre diferentes escenarios de demostración
  void _switchDemoScenario() {
    if (!_hasCompleteProfile) return;

    SampleData.switchScenario();

    setState(() {
      _nextAppointment = SampleData.getCurrentScenarioNextAppointment();
      _paymentSummary = null; // Será manejado por los servicios reales
      _appointmentStats = SampleData.getCurrentScenarioAppointmentStats();
    });

    // Mostrar un mensaje indicando el cambio de escenario
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_getScenarioMessage()),
        backgroundColor: Colors.blue.shade600,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _getScenarioMessage() {
    final nextAppointment = _nextAppointment;
    final paymentSummary = _paymentSummary;

    if (nextAppointment == null && (paymentSummary?.totalEarnings ?? 0) == 0) {
      return '👶 Vista: Profesional Nuevo (sin citas ni ingresos)';
    } else if (nextAppointment != null && nextAppointment.isToday) {
      return '🔥 Vista: Profesional Muy Activo (cita hoy + altos ingresos)';
    } else {
      return '✨ Vista: Profesional Establecido (con citas e ingresos regulares)';
    }
  }

  void _showFeatureInDevelopment(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature - Funcionalidad en desarrollo'),
        backgroundColor: Colors.blue.shade600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _navigateToProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfessionalProfileScreen(),
      ),
    );
  }
}

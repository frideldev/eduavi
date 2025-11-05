import 'package:flutter/material.dart';
import '../../core/models/professional_profile.dart';
import '../../core/services/professional_profile_service.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/main_layout.dart';
import 'professional_profile_edit_screen.dart';

class ProfessionalProfileScreen extends StatefulWidget {
  const ProfessionalProfileScreen({super.key});

  @override
  State<ProfessionalProfileScreen> createState() =>
      _ProfessionalProfileScreenState();
}

class _ProfessionalProfileScreenState extends State<ProfessionalProfileScreen> {
  final ProfessionalProfileService _profileService =
      ProfessionalProfileService();
  ProfessionalProfile? _profile;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final profile = await _profileService.getCurrentUserProfile();
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentIndex: -1, // No está en el bottom nav
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Mi Perfil Profesional'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            if (_profile != null)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _navigateToEditProfile(),
              ),
          ],
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Error al cargar el perfil',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProfile,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_profile == null) {
      return _buildCreateProfileView();
    }

    return _buildProfileView();
  }

  Widget _buildCreateProfileView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_add_outlined,
              size: 80,
              color: Colors.blue.shade400,
            ),
            const SizedBox(height: 24),
            const Text(
              'Completa tu Perfil Profesional',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: EduaviColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Para comenzar a recibir solicitudes de padres y educadores, necesitas completar tu perfil profesional con tu información especializada.',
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
                onPressed: () => _navigateToEditProfile(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Crear Perfil Profesional',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileHeader(),
          const SizedBox(height: 24),
          _buildVerificationStatus(),
          const SizedBox(height: 24),
          _buildBasicInfo(),
          const SizedBox(height: 24),
          _buildProfessionalInfo(),
          const SizedBox(height: 24),
          _buildServicesAndPricing(),
          const SizedBox(height: 24),
          _buildRatingsAndReviews(),
          const SizedBox(height: 24),
          _buildContactInfo(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade600, Colors.blue.shade500],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                backgroundImage: _profile!.hasProfileImage
                    ? NetworkImage(_profile!.profileImageUrl!)
                    : null,
                child: !_profile!.hasProfileImage
                    ? Text(
                        _profile!.firstName[0] + _profile!.lastName[0],
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _profile!.fullName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _profile!.profession,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _profile!.experienceText,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _profile!.specialization,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationStatus() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            _profile!.isVerified ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _profile!.isVerified
              ? Colors.green.shade200
              : Colors.orange.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _profile!.isVerified ? Icons.verified : Icons.pending,
            color: _profile!.isVerified
                ? Colors.green.shade600
                : Colors.orange.shade600,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _profile!.isVerified
                      ? 'Perfil Verificado'
                      : 'Verificación Pendiente',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _profile!.isVerified
                        ? Colors.green.shade700
                        : Colors.orange.shade700,
                  ),
                ),
                Text(
                  _profile!.isVerified
                      ? 'Tu perfil ha sido verificado por nuestro equipo'
                      : 'Tu perfil está en proceso de verificación',
                  style: TextStyle(
                    fontSize: 14,
                    color: _profile!.isVerified
                        ? Colors.green.shade600
                        : Colors.orange.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfo() {
    return _buildSection(
      title: 'Información Personal',
      icon: Icons.person_outline,
      child: Column(
        children: [
          _buildInfoRow('Email', _profile!.email),
          _buildInfoRow('Teléfono', _profile!.phone),
          _buildInfoRow('Ciudad', _profile!.city),
          _buildInfoRow('Estado', _profile!.state),
          if (_profile!.description.isNotEmpty)
            _buildInfoRow('Descripción', _profile!.description,
                isMultiline: true),
        ],
      ),
    );
  }

  Widget _buildProfessionalInfo() {
    return _buildSection(
      title: 'Información Profesional',
      icon: Icons.work_outline,
      child: Column(
        children: [
          _buildInfoRow('Licencia Profesional', _profile!.licenseNumber),
          _buildInfoRow('Institución/Clínica', _profile!.clinicOrInstitution),
          _buildInfoRow('Educación', _profile!.education, isMultiline: true),
          if (_profile!.certifications.isNotEmpty)
            _buildInfoRow(
                'Certificaciones', _profile!.certifications.join(', '),
                isMultiline: true),
          if (_profile!.languages.isNotEmpty)
            _buildInfoRow('Idiomas', _profile!.languages.join(', ')),
        ],
      ),
    );
  }

  Widget _buildServicesAndPricing() {
    return _buildSection(
      title: 'Servicios y Precios',
      icon: Icons.medical_services_outlined,
      child: Column(
        children: [
          if (_profile!.servicesOffered.isNotEmpty) ...[
            const Text(
              'Servicios Ofrecidos:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: EduaviColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _profile!.servicesOffered
                  .map((service) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Text(
                          service,
                          style: TextStyle(
                            color: Colors.blue.shade700,
                            fontSize: 14,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ],
          if (_profile!.pricing.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Precios de Consulta:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: EduaviColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ..._profile!.pricing.entries.map(
              (entry) => _buildInfoRow(entry.key, '\$${entry.value}'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRatingsAndReviews() {
    return _buildSection(
      title: 'Calificaciones y Reseñas',
      icon: Icons.star_outline,
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.star,
                color: Colors.amber.shade600,
                size: 28,
              ),
              const SizedBox(width: 8),
              Text(
                _profile!.rating > 0
                    ? _profile!.rating.toStringAsFixed(1)
                    : '0.0',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${_profile!.totalReviews} reseñas)',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          if (_profile!.reviews.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Reseñas Recientes:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: EduaviColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ..._profile!.reviews
                .take(3)
                .map((review) => _buildReviewCard(review)),
          ],
        ],
      ),
    );
  }

  Widget _buildContactInfo() {
    return _buildSection(
      title: 'Información de Contacto',
      icon: Icons.contact_phone_outlined,
      child: Column(
        children: [
          _buildInfoRow('Dirección', _profile!.address, isMultiline: true),
          if (_profile!.socialLinks.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Redes Sociales:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: EduaviColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ..._profile!.socialLinks.entries.map(
              (entry) => _buildInfoRow(entry.key, entry.value.toString()),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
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
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: Colors.blue.shade600,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isMultiline = false}) {
    if (value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              color: EduaviColors.textPrimary,
            ),
            maxLines: isMultiline ? null : 1,
            overflow: isMultiline ? null : TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ProfessionalReview review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                review.userName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: EduaviColors.textPrimary,
                ),
              ),
              const Spacer(),
              Row(
                children: List.generate(
                    5,
                    (index) => Icon(
                          Icons.star,
                          size: 14,
                          color: index < review.rating
                              ? Colors.amber.shade600
                              : Colors.grey.shade300,
                        )),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            review.comment,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfessionalProfileEditScreen(
          profile: _profile,
        ),
      ),
    );

    if (result == true) {
      _loadProfile();
    }
  }
}

import 'package:flutter/material.dart';
import '../../core/widgets/main_layout.dart';
import '../../core/theme/colors.dart';
import '../../core/services/professional_profile_service.dart';
import '../../core/models/professional_profile.dart';
import '../appointments/quick_booking_screen.dart';
import 'expert_profile_screen.dart';

class ExpertsScreen extends StatefulWidget {
  const ExpertsScreen({super.key});

  @override
  State<ExpertsScreen> createState() => _ExpertsScreenState();
}

class _ExpertsScreenState extends State<ExpertsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ProfessionalProfileService _profileService =
      ProfessionalProfileService();
  String _selectedSpecialty = 'Todas';
  String _selectedAvailability = 'Todas';
  String _searchQuery = '';

  List<ProfessionalProfile> _allExperts = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<ProfessionalProfile> get _filteredExperts {
    return _allExperts.where((expert) {
      final matchesSearch =
          expert.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              expert.profession
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              expert.specialization
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase());

      final matchesSpecialty = _selectedSpecialty == 'Todas' ||
          expert.profession == _selectedSpecialty ||
          expert.specialization == _selectedSpecialty;

      final matchesAvailability = _selectedAvailability == 'Todas' ||
          (_selectedAvailability == 'Disponible' && expert.isActive) ||
          (_selectedAvailability == 'Ocupado' && !expert.isActive);

      return matchesSearch && matchesSpecialty && matchesAvailability;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadExperts();
  }

  Future<void> _loadExperts() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final experts = await _profileService.getAllProfessionalProfiles();

      setState(() {
        _allExperts = experts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error al cargar especialistas: $e';
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentIndex: 3,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFAE6),
              Color(0xFFF8FAFC),
              Colors.white,
            ],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Directorio de Especialistas',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: EduaviColors.buttonPrimary,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Encuentra el especialista ideal para tu necesidad',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: EduaviColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),

              // Buscador
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: _buildSearchBar(),
              ),

              const SizedBox(height: 16),

              // Filtros
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: _buildFilters(),
              ),

              const SizedBox(height: 16),

              // Estadísticas rápidas
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: _buildQuickStats(),
              ),

              const SizedBox(height: 16),

              // Lista de especialistas
              Expanded(
                child: _buildExpertsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Buscar especialista, área de especialización...',
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: EduaviColors.blue,
            size: 24,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: Colors.grey.shade400,
                    size: 20,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(
          child: _buildFilterDropdown(
            'Especialidad',
            _selectedSpecialty,
            ['Todas', 'Dislexia', 'TDAH', 'TEA', 'Discalculia', 'Disgrafía'],
            (value) => setState(() => _selectedSpecialty = value!),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildFilterDropdown(
            'Disponibilidad',
            _selectedAvailability,
            ['Todas', 'Disponible', 'Ocupado'],
            (value) => setState(() => _selectedAvailability = value!),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterDropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: EduaviColors.blue),
          style: const TextStyle(
            color: EduaviColors.textPrimary,
            fontSize: 14,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final availableExperts = _allExperts.where((e) => e.isActive).length;
    final verifiedExperts = _allExperts.where((e) => e.isVerified).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EduaviColors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EduaviColors.blue.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: EduaviColors.blue,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${_filteredExperts.length} especialistas encontrados • $availableExperts activos • $verifiedExperts verificados',
              style: TextStyle(
                color: EduaviColors.blue,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpertsList() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(EduaviColors.primary),
            ),
            SizedBox(height: 16),
            Text(
              'Cargando especialistas...',
              style: TextStyle(
                color: EduaviColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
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
              'Error al cargar especialistas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadExperts,
              style: ElevatedButton.styleFrom(
                backgroundColor: EduaviColors.primary,
              ),
              child: const Text(
                'Reintentar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    if (_filteredExperts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No se encontraron especialistas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _allExperts.isEmpty
                  ? 'No hay especialistas registrados aún'
                  : 'Intenta ajustar los filtros de búsqueda',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      itemCount: _filteredExperts.length,
      itemBuilder: (context, index) {
        final expert = _filteredExperts[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: _buildExpertCard(expert),
        );
      },
    );
  }

  Widget _buildExpertCard(ProfessionalProfile expert) {
    final isAvailable = expert.isActive;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con foto, nombre y disponibilidad
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: EduaviColors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: expert.hasProfileImage
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Image.network(
                          expert.profileImageUrl!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.person,
                            color: EduaviColors.primary,
                            size: 30,
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.person,
                        color: EduaviColors.blue,
                        size: 30,
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            expert.fullName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: EduaviColors.textPrimary,
                            ),
                          ),
                        ),
                        if (expert.isVerified)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified,
                                  size: 12,
                                  color: Colors.green.shade700,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  'Verificado',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${expert.profession} • ${expert.specialization}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: EduaviColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      expert.experienceText,
                      style: const TextStyle(
                        fontSize: 12,
                        color: EduaviColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color:
                      isAvailable ? EduaviColors.success : EduaviColors.warning,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isAvailable ? 'Disponible' : 'Ocupado',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Rating y reviews
          if (expert.rating > 0)
            Row(
              children: [
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < expert.rating.floor()
                          ? Icons.star
                          : Icons.star_border,
                      color: Colors.amber.shade600,
                      size: 16,
                    );
                  }),
                ),
                const SizedBox(width: 8),
                Text(
                  '${expert.rating.toStringAsFixed(1)} (${expert.totalReviews} reseñas)',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: EduaviColors.textPrimary,
                  ),
                ),
              ],
            ),

          const SizedBox(height: 12),

          // Información adicional
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildInfoChip(
                  Icons.location_on, '${expert.city}, ${expert.state}'),
              if (expert.languages.isNotEmpty)
                _buildInfoChip(Icons.language, expert.languages.join(', ')),
              _buildInfoChip(Icons.school, expert.education),
            ],
          ),

          const SizedBox(height: 16),

          // Servicios ofrecidos
          if (expert.servicesOffered.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Servicios:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: EduaviColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: expert.servicesOffered
                      .take(3)
                      .map((service) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: EduaviColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: EduaviColors.primary.withOpacity(0.2)),
                            ),
                            child: Text(
                              service,
                              style: const TextStyle(
                                fontSize: 11,
                                color: EduaviColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
              ],
            ),

          // Precio y botones de acción
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Consulta',
                    style: TextStyle(
                      fontSize: 12,
                      color: EduaviColors.textSecondary,
                    ),
                  ),
                  Text(
                    '\$${(expert.pricing['hourlyRate'] ?? 0).toStringAsFixed(0)}/hora',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: EduaviColors.primary,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ExpertProfileScreen(expert: expert),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: EduaviColors.blue),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Ver Perfil',
                      style: TextStyle(
                        color: EduaviColors.blue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: isAvailable
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    QuickBookingScreen(expert: expert),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EduaviColors.blue,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      isAvailable ? 'Reservar Cita' : 'No Disponible',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: IntrinsicWidth(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: EduaviColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text.length > 25 ? '${text.substring(0, 25)}...' : text,
                style: const TextStyle(
                  fontSize: 11,
                  color: EduaviColors.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

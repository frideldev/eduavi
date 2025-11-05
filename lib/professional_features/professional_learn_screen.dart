import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/main_layout.dart';
import '../../core/models/workshop.dart';
import '../../core/services/workshop_service.dart';

class ProfessionalLearnScreen extends StatefulWidget {
  const ProfessionalLearnScreen({super.key});

  @override
  State<ProfessionalLearnScreen> createState() =>
      _ProfessionalLearnScreenState();
}

class _ProfessionalLearnScreenState extends State<ProfessionalLearnScreen> {
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  WorkshopCategory? _selectedCategory;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentIndex: 1,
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
          child: RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: CustomScrollView(
              slivers: [
                // Header con título y acción de crear
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: _buildHeader(),
                  ),
                ),

                // Taller activo/destacado
                if (_currentUser != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: _buildActiveWorkshopSection(),
                    ),
                  ),

                // Estadísticas rápidas
                if (_currentUser != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: _buildStatsSection(),
                    ),
                  ),

                // Mis Talleres
                if (_currentUser != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: _buildMyWorkshopsSection(),
                    ),
                  ),

                // Explorar Talleres
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: _buildExploreSection(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Formación',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Crea y participa en talleres profesionales',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            // Scroll to "Mis Talleres" section o mostrar búsqueda
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Usa la tarjeta "Crear Taller" en la sección Mis Talleres'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          icon: Icon(
            Icons.search,
            color: Colors.grey.shade600,
            size: 28,
          ),
        ),
      ],
    );
  }

  // Sección de taller activo/destacado
  Widget _buildActiveWorkshopSection() {
    if (_currentUser == null) return const SizedBox.shrink();

    return StreamBuilder<Workshop?>(
      stream: WorkshopService.getActiveWorkshop(_currentUser!.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return _buildEmptyActiveWorkshop();
        }

        final workshop = snapshot.data!;
        return _buildActiveWorkshopCard(workshop);
      },
    );
  }

  Widget _buildEmptyActiveWorkshop() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [EduaviColors.primary.withOpacity(0.1), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EduaviColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.school_outlined,
            size: 48,
            color: EduaviColors.primary.withOpacity(0.6),
          ),
          const SizedBox(height: 12),
          const Text(
            'No tienes talleres activos',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: EduaviColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '¡Crea tu primer taller y comparte tu conocimiento!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveWorkshopCard(Workshop workshop) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [EduaviColors.primary, EduaviColors.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: EduaviColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      workshop.status.icon,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      workshop.status.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.white.withOpacity(0.8),
                size: 16,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            workshop.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            workshop.shortDescription,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildWorkshopInfo(Icons.people,
                  '${workshop.currentParticipants}/${workshop.maxParticipants}'),
              const SizedBox(width: 16),
              _buildWorkshopInfo(Icons.schedule, workshop.formattedDuration),
              const SizedBox(width: 16),
              _buildWorkshopInfo(Icons.attach_money, workshop.formattedPrice),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkshopInfo(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: Colors.white.withOpacity(0.8),
          size: 16,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // Sección de estadísticas
  Widget _buildStatsSection() {
    if (_currentUser == null) return const SizedBox.shrink();

    return FutureBuilder<Map<String, dynamic>>(
      future: WorkshopService.getFacilitatorStats(_currentUser!.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final stats = snapshot.data!;
        return Row(
          children: [
            Expanded(
                child: _buildStatCard(
                    'Talleres',
                    stats['totalWorkshops'].toString(),
                    Icons.school,
                    Colors.blue)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildStatCard(
                    'Participantes',
                    stats['totalParticipants'].toString(),
                    Icons.people,
                    Colors.green)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildStatCard(
                    'Rating',
                    stats['averageRating'].toStringAsFixed(1),
                    Icons.star,
                    Colors.orange)),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: EduaviColors.textPrimary,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // Sección "Mis Talleres"
  Widget _buildMyWorkshopsSection() {
    if (_currentUser == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Mis Talleres',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: EduaviColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                // Navegar a pantalla completa de mis talleres
              },
              child: const Text('Ver todos'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: StreamBuilder<List<Workshop>>(
            stream: WorkshopService.getMyWorkshops(_currentUser!.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final workshops = snapshot.data ?? [];

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: workshops.length + 1, // +1 para la tarjeta de crear
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildCreateWorkshopCard();
                  }
                  return _buildWorkshopCard(workshops[index - 1]);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCreateWorkshopCard() {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: EduaviColors.primary.withOpacity(0.3),
          width: 2,
          style: BorderStyle.solid,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _showCreateWorkshopModal,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: EduaviColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add,
                    color: EduaviColors.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Crear Taller',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: EduaviColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Comparte tu conocimiento',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWorkshopCard(Workshop workshop) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(workshop.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    workshop.status.icon,
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.more_vert,
                  size: 16,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              workshop.title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: EduaviColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              workshop.category.displayName,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Icon(
                  Icons.people,
                  size: 12,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 4),
                Text(
                  '${workshop.currentParticipants}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const Spacer(),
                Text(
                  workshop.formattedPrice,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: EduaviColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Sección "Explorar Talleres"
  Widget _buildExploreSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Explorar Talleres',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: EduaviColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 240,
          child: StreamBuilder<List<Workshop>>(
            stream: WorkshopService.exploreWorkshops(limit: 10),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final workshops = snapshot.data ?? [];

              if (workshops.isEmpty) {
                return _buildEmptyExploreSection();
              }

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: workshops.length,
                itemBuilder: (context, index) {
                  return _buildExploreWorkshopCard(workshops[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyExploreSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.explore_outlined,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'No hay talleres disponibles',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '¡Sé el primero en crear un taller!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExploreWorkshopCard(Workshop workshop) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen del taller (placeholder)
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _getCategoryColor(workshop.category).withOpacity(0.7),
                  _getCategoryColor(workshop.category),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Center(
              child: Icon(
                _getCategoryIcon(workshop.category),
                color: Colors.white,
                size: 32,
              ),
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workshop.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: EduaviColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Por ${workshop.facilitatorName}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Icon(
                        Icons.people,
                        size: 12,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${workshop.currentParticipants}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const Spacer(),
                      if (workshop.rating > 0) ...[
                        Icon(
                          Icons.star,
                          size: 12,
                          color: Colors.amber.shade600,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          workshop.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    workshop.formattedPrice,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: EduaviColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helpers
  Color _getStatusColor(WorkshopStatus status) {
    switch (status) {
      case WorkshopStatus.draft:
        return Colors.grey;
      case WorkshopStatus.published:
        return Colors.green;
      case WorkshopStatus.inProgress:
        return Colors.blue;
      case WorkshopStatus.completed:
        return Colors.purple;
      case WorkshopStatus.cancelled:
        return Colors.red;
    }
  }

  Color _getCategoryColor(WorkshopCategory category) {
    switch (category) {
      case WorkshopCategory.autism:
        return Colors.blue;
      case WorkshopCategory.adhd:
        return Colors.orange;
      case WorkshopCategory.speechTherapy:
        return Colors.green;
      case WorkshopCategory.occupationalTherapy:
        return Colors.purple;
      case WorkshopCategory.psychology:
        return Colors.teal;
      case WorkshopCategory.education:
        return Colors.indigo;
      case WorkshopCategory.parentTraining:
        return Colors.pink;
      case WorkshopCategory.professional:
        return Colors.amber;
      case WorkshopCategory.other:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(WorkshopCategory category) {
    switch (category) {
      case WorkshopCategory.autism:
        return Icons.psychology;
      case WorkshopCategory.adhd:
        return Icons.speed;
      case WorkshopCategory.speechTherapy:
        return Icons.record_voice_over;
      case WorkshopCategory.occupationalTherapy:
        return Icons.healing;
      case WorkshopCategory.psychology:
        return Icons.psychology_outlined;
      case WorkshopCategory.education:
        return Icons.school;
      case WorkshopCategory.parentTraining:
        return Icons.family_restroom;
      case WorkshopCategory.professional:
        return Icons.work;
      case WorkshopCategory.other:
        return Icons.category;
    }
  }

  // Modal para crear taller
  void _showCreateWorkshopModal() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Modal de crear taller - En desarrollo'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}

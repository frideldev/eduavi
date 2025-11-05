import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/colors.dart';
import '../../core/widgets/main_layout.dart';
import '../../core/models/professional_resource.dart';
import '../../core/services/resource_service.dart';

class ProfessionalResourcesScreen extends StatefulWidget {
  const ProfessionalResourcesScreen({super.key});

  @override
  State<ProfessionalResourcesScreen> createState() =>
      _ProfessionalResourcesScreenState();
}

class _ProfessionalResourcesScreenState
    extends State<ProfessionalResourcesScreen> {
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  ResourceCategory? _selectedCategory;
  ResourceType? _selectedType;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentIndex: 2,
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
                // Header con título y acción de subir recurso
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: _buildHeader(),
                  ),
                ),

                // Recurso destacado/reciente del autor
                if (_currentUser != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: _buildFeaturedResourceSection(),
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

                // Mis Recursos
                if (_currentUser != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: _buildMyResourcesSection(),
                    ),
                  ),

                // Explorar por Categorías
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: _buildCategoriesSection(),
                  ),
                ),

                // Recursos Populares
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: _buildTrendingSection(),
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
                'Recursos',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Comparte y descubre material didáctico',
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
            // Scroll to "Mis Recursos" o mostrar búsqueda
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Usa la tarjeta "Subir Recurso" en la sección Mis Recursos'),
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

  // Sección de recurso destacado/reciente
  Widget _buildFeaturedResourceSection() {
    if (_currentUser == null) return const SizedBox.shrink();

    return StreamBuilder<ProfessionalResource?>(
      stream: ResourceService.getFeaturedResource(_currentUser!.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return _buildEmptyFeaturedResource();
        }

        final resource = snapshot.data!;
        return _buildFeaturedResourceCard(resource);
      },
    );
  }

  Widget _buildEmptyFeaturedResource() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade500.withOpacity(0.1), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade500.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.folder_outlined,
            size: 48,
            color: Colors.green.shade500.withOpacity(0.6),
          ),
          const SizedBox(height: 12),
          const Text(
            'No tienes recursos publicados',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: EduaviColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '¡Comparte tu material didáctico con la comunidad!',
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

  Widget _buildFeaturedResourceCard(ProfessionalResource resource) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade500, Colors.green.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.shade500.withOpacity(0.3),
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
                      resource.type.icon,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      resource.type.displayName,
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
            resource.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            resource.shortDescription,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildResourceInfo(Icons.download, resource.formattedDownloads),
              const SizedBox(width: 16),
              _buildResourceInfo(
                  Icons.visibility, '${resource.viewCount} vistas'),
              const SizedBox(width: 16),
              _buildResourceInfo(Icons.star, resource.formattedRating),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResourceInfo(IconData icon, String text) {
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
      future: ResourceService.getAuthorStats(_currentUser!.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final stats = snapshot.data!;
        return Row(
          children: [
            Expanded(
                child: _buildStatCard(
                    'Recursos',
                    stats['totalResources'].toString(),
                    Icons.folder,
                    Colors.blue)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildStatCard(
                    'Descargas',
                    stats['totalDownloads'].toString(),
                    Icons.download,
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

  // Sección "Mis Recursos"
  Widget _buildMyResourcesSection() {
    if (_currentUser == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Mis Recursos',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: EduaviColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                // Navegar a pantalla completa de mis recursos
              },
              child: const Text('Ver todos'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: StreamBuilder<List<ProfessionalResource>>(
            stream: ResourceService.getMyResources(_currentUser!.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final resources = snapshot.data ?? [];

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: resources.length + 1, // +1 para la tarjeta de subir
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildUploadResourceCard();
                  }
                  return _buildResourceCard(resources[index - 1]);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUploadResourceCard() {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.green.shade500.withOpacity(0.3),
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
          onTap: _showUploadResourceModal,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade500.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.upload_file,
                    color: Colors.green.shade500,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Subir Recurso',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: EduaviColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Comparte tu material',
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

  Widget _buildResourceCard(ProfessionalResource resource) {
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
                    color: _getStatusColor(resource.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    resource.status.icon,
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
              resource.title,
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
              resource.type.displayName,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Icon(
                  Icons.download,
                  size: 12,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 4),
                Text(
                  '${resource.downloadCount}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const Spacer(),
                if (resource.rating > 0) ...[
                  Icon(
                    Icons.star,
                    size: 12,
                    color: Colors.amber.shade600,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    resource.rating.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Sección de categorías
  Widget _buildCategoriesSection() {
    final mainCategories = [
      ResourceCategory.autism,
      ResourceCategory.adhd,
      ResourceCategory.speechTherapy,
      ResourceCategory.occupationalTherapy,
      ResourceCategory.psychology,
      ResourceCategory.education,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Explorar por Categoría',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: EduaviColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: mainCategories.length,
            itemBuilder: (context, index) {
              final category = mainCategories[index];
              return _buildCategoryCard(category);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(ResourceCategory category) {
    final color = _getCategoryColor(category);
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Navegar a recursos de esta categoría
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getCategoryIcon(category),
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  category.displayName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Sección de recursos populares
  Widget _buildTrendingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recursos Populares',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: EduaviColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 240,
          child: StreamBuilder<List<ProfessionalResource>>(
            stream: ResourceService.getTrendingResources(limit: 10),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final resources = snapshot.data ?? [];

              if (resources.isEmpty) {
                return _buildEmptyTrendingSection();
              }

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: resources.length,
                itemBuilder: (context, index) {
                  return _buildTrendingResourceCard(resources[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyTrendingSection() {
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
            Icons.trending_up_outlined,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'No hay recursos populares aún',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '¡Sé el primero en compartir contenido!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendingResourceCard(ProfessionalResource resource) {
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
          // Imagen del recurso (placeholder)
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _getCategoryColor(resource.category).withOpacity(0.7),
                  _getCategoryColor(resource.category),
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
                _getTypeIcon(resource.type),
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
                    resource.title,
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
                    'Por ${resource.authorName}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Icon(
                        Icons.download,
                        size: 12,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${resource.downloadCount}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const Spacer(),
                      if (resource.rating > 0) ...[
                        Icon(
                          Icons.star,
                          size: 12,
                          color: Colors.amber.shade600,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          resource.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color:
                          _getCategoryColor(resource.category).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      resource.category.displayName,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: _getCategoryColor(resource.category),
                      ),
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
  Color _getStatusColor(ResourceStatus status) {
    switch (status) {
      case ResourceStatus.draft:
        return Colors.grey;
      case ResourceStatus.pendingReview:
        return Colors.orange;
      case ResourceStatus.approved:
        return Colors.green;
      case ResourceStatus.rejected:
        return Colors.red;
      case ResourceStatus.archived:
        return Colors.purple;
    }
  }

  Color _getCategoryColor(ResourceCategory category) {
    switch (category) {
      case ResourceCategory.autism:
        return Colors.blue;
      case ResourceCategory.adhd:
        return Colors.orange;
      case ResourceCategory.speechTherapy:
        return Colors.green;
      case ResourceCategory.occupationalTherapy:
        return Colors.purple;
      case ResourceCategory.psychology:
        return Colors.teal;
      case ResourceCategory.education:
        return Colors.indigo;
      case ResourceCategory.parentSupport:
        return Colors.pink;
      case ResourceCategory.assessment:
        return Colors.brown;
      case ResourceCategory.intervention:
        return Colors.red;
      case ResourceCategory.development:
        return Colors.lime;
      case ResourceCategory.behavior:
        return Colors.amber;
      case ResourceCategory.communication:
        return Colors.cyan;
      case ResourceCategory.motor:
        return Colors.deepOrange;
      case ResourceCategory.sensory:
        return Colors.deepPurple;
      case ResourceCategory.social:
        return Colors.lightGreen;
      case ResourceCategory.cognitive:
        return Colors.blueGrey;
      case ResourceCategory.other:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(ResourceCategory category) {
    switch (category) {
      case ResourceCategory.autism:
        return Icons.psychology;
      case ResourceCategory.adhd:
        return Icons.speed;
      case ResourceCategory.speechTherapy:
        return Icons.record_voice_over;
      case ResourceCategory.occupationalTherapy:
        return Icons.healing;
      case ResourceCategory.psychology:
        return Icons.psychology_outlined;
      case ResourceCategory.education:
        return Icons.school;
      case ResourceCategory.parentSupport:
        return Icons.family_restroom;
      case ResourceCategory.assessment:
        return Icons.assignment;
      case ResourceCategory.intervention:
        return Icons.build;
      case ResourceCategory.development:
        return Icons.trending_up;
      case ResourceCategory.behavior:
        return Icons.mood;
      case ResourceCategory.communication:
        return Icons.chat;
      case ResourceCategory.motor:
        return Icons.directions_run;
      case ResourceCategory.sensory:
        return Icons.touch_app;
      case ResourceCategory.social:
        return Icons.people;
      case ResourceCategory.cognitive:
        return Icons.memory;
      case ResourceCategory.other:
        return Icons.category;
    }
  }

  IconData _getTypeIcon(ResourceType type) {
    switch (type) {
      case ResourceType.evaluationProtocol:
        return Icons.assignment;
      case ResourceType.interventionPlan:
        return Icons.psychology;
      case ResourceType.therapeuticMaterial:
        return Icons.healing;
      case ResourceType.reportTemplate:
        return Icons.description;
      case ResourceType.researchPaper:
        return Icons.science;
      case ResourceType.digitalTool:
        return Icons.computer;
      case ResourceType.worksheet:
        return Icons.assignment_turned_in;
      case ResourceType.guide:
        return Icons.book;
      case ResourceType.checklist:
        return Icons.checklist;
      case ResourceType.other:
        return Icons.folder;
    }
  }

  // Modal para subir recurso
  void _showUploadResourceModal() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Modal de subir recurso - En desarrollo'),
        backgroundColor: Colors.green,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/widgets/main_layout.dart';
import '../../core/theme/colors.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Simulamos los créditos del usuario (en una app real vendría de una API)
  final int userCredits = 450; // Créditos acumulados
  final String currentLevel = "Educador Comprometido"; // Nivel actual
  final int workshopsCompleted = 3;
  final int expertsConsulted = 2;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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
              // Header con créditos
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recursos Educativos',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: EduaviColors.buttonPrimary,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Materiales didácticos especializados',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: EduaviColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 16),
                    _buildCreditsCard(),
                  ],
                ),
              ),

              // Sección de recursos más populares
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: _buildPopularResources(),
              ),

              const SizedBox(height: 16),

              // Tabs para recursos gratuitos y pagados
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24.0),
                decoration: BoxDecoration(
                  color: Colors.white,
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
                  indicatorColor: EduaviColors.primary,
                  indicatorWeight: 3,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: EduaviColors.primary,
                  unselectedLabelColor: EduaviColors.textSecondary,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: 14,
                  ),
                  tabs: const [
                    Tab(text: 'Recursos Gratuitos'),
                    Tab(text: 'Recursos Premium'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildFreeResources(),
                    _buildPremiumResources(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreditsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            EduaviColors.primary,
            EduaviColors.primary.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: EduaviColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Créditos Educativos',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$userCredits CE',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  currentLevel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildAchievementChip(
                    '$workshopsCompleted talleres', Icons.school),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAchievementChip(
                    '$expertsConsulted consultas', Icons.people),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '• Participa en talleres: +100 CE\n• Consulta especialistas: +50 CE\n• Completa evaluaciones: +25 CE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularResources() {
    final popularResources = [
      {
        'title': 'Guía Práctica: Dislexia en el Aula',
        'downloads': '2.3k',
        'type': 'PDF',
        'category': 'Dislexia',
      },
      {
        'title': 'Estrategias para TDAH',
        'downloads': '1.8k',
        'type': 'Video',
        'category': 'TDAH',
      },
      {
        'title': 'Actividades TEA',
        'downloads': '1.5k',
        'type': 'Pack',
        'category': 'TEA',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.trending_up,
              color: EduaviColors.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Más Descargados',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: EduaviColors.textPrimary,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: popularResources.length,
            itemBuilder: (context, index) {
              final resource = popularResources[index];
              return Container(
                width: 200,
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: EduaviColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            resource['type']!,
                            style: const TextStyle(
                              color: EduaviColors.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            const Icon(Icons.download,
                                size: 12, color: EduaviColors.textSecondary),
                            const SizedBox(width: 2),
                            Text(
                              resource['downloads']!,
                              style: const TextStyle(
                                fontSize: 10,
                                color: EduaviColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      resource['title']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: EduaviColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      resource['category']!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: EduaviColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFreeResources() {
    final freeResources = [
      {
        'title': 'Checklist: Señales de Dislexia',
        'description':
            'Lista de verificación para identificar signos tempranos',
        'type': 'PDF',
        'category': 'Dislexia',
        'creditsRequired': 0,
        'canAccess': true,
        'downloads': '1.2k',
      },
      {
        'title': 'Ejercicios de Atención para TDAH',
        'description': 'Actividades prácticas para mejorar la concentración',
        'type': 'Pack',
        'category': 'TDAH',
        'creditsRequired': 50,
        'canAccess': userCredits >= 50,
        'downloads': '890',
      },
      {
        'title': 'Guía de Comunicación TEA',
        'description': 'Estrategias de comunicación efectiva',
        'type': 'PDF',
        'category': 'TEA',
        'creditsRequired': 75,
        'canAccess': userCredits >= 75,
        'downloads': '654',
      },
      {
        'title': 'Herramientas de Evaluación Básica',
        'description': 'Instrumentos simples de evaluación educativa',
        'type': 'Formularios',
        'category': 'Evaluación',
        'creditsRequired': 100,
        'canAccess': userCredits >= 100,
        'downloads': '432',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: ListView.builder(
        itemCount: freeResources.length,
        itemBuilder: (context, index) {
          final resource = freeResources[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: _buildResourceCard(resource, isFree: true),
          );
        },
      ),
    );
  }

  Widget _buildPremiumResources() {
    final premiumResources = [
      {
        'title': 'Programa Completo: Intervención en Dislexia',
        'description':
            'Curso estructurado con videos, actividades y evaluaciones',
        'type': 'Curso',
        'category': 'Dislexia',
        'price': '\$45',
        'originalPrice': '\$60',
        'downloads': '156',
      },
      {
        'title': 'Kit Profesional TDAH',
        'description': 'Herramientas completas para profesionales',
        'type': 'Kit',
        'category': 'TDAH',
        'price': '\$35',
        'originalPrice': null,
        'downloads': '89',
      },
      {
        'title': 'Manual TEA: Estrategias Avanzadas',
        'description': 'Técnicas especializadas basadas en evidencia',
        'type': 'Manual',
        'category': 'TEA',
        'price': '\$55',
        'originalPrice': '\$70',
        'downloads': '67',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: ListView.builder(
        itemCount: premiumResources.length,
        itemBuilder: (context, index) {
          final resource = premiumResources[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: _buildResourceCard(resource, isFree: false),
          );
        },
      ),
    );
  }

  Widget _buildResourceCard(Map<String, dynamic> resource,
      {required bool isFree}) {
    final canAccess = isFree ? (resource['canAccess'] as bool) : true;
    final creditsRequired = isFree ? (resource['creditsRequired'] as int) : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: !canAccess ? Border.all(color: Colors.grey.shade300) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(canAccess ? 0.05 : 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con tipo y descargas
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: EduaviColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  resource['type'],
                  style: const TextStyle(
                    color: EduaviColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  resource['category'],
                  style: const TextStyle(
                    fontSize: 9,
                    color: EduaviColors.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.download,
                      size: 12, color: EduaviColors.textSecondary),
                  const SizedBox(width: 2),
                  Text(
                    resource['downloads'],
                    style: const TextStyle(
                      fontSize: 10,
                      color: EduaviColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Título y descripción
          Text(
            resource['title'],
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: canAccess
                  ? EduaviColors.textPrimary
                  : EduaviColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            resource['description'],
            style: TextStyle(
              fontSize: 14,
              color:
                  canAccess ? EduaviColors.textSecondary : Colors.grey.shade400,
            ),
          ),

          const SizedBox(height: 16),

          // Precio o créditos requeridos
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isFree) ...[
                if (creditsRequired == 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: EduaviColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'GRATIS',
                      style: TextStyle(
                        color: EduaviColors.success,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      Icon(
                        Icons.stars,
                        size: 16,
                        color: canAccess
                            ? EduaviColors.primary
                            : Colors.grey.shade400,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$creditsRequired CE',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: canAccess
                              ? EduaviColors.primary
                              : Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
              ] else ...[
                Row(
                  children: [
                    if (resource['originalPrice'] != null) ...[
                      Text(
                        resource['originalPrice'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: EduaviColors.textSecondary,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      resource['price'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: EduaviColors.primary,
                      ),
                    ),
                  ],
                ),
              ],

              // Botón de acción
              ElevatedButton(
                onPressed: canAccess
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isFree
                                ? 'Descargando: ${resource['title']}'
                                : 'Comprando: ${resource['title']}'),
                            backgroundColor: EduaviColors.success,
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      canAccess ? EduaviColors.primary : Colors.grey.shade300,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  canAccess
                      ? (isFree ? 'Descargar' : 'Comprar')
                      : 'Necesitas ${creditsRequired - userCredits} CE más',
                  style: TextStyle(
                    color: canAccess ? Colors.white : Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

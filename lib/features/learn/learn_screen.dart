import 'package:flutter/material.dart';
import '../../core/widgets/main_layout.dart';
import '../../core/theme/colors.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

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
      currentIndex: 1,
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
                      'Aprende',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: EduaviColors.buttonPrimary,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Descubre nuevos conocimientos y habilidades',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: EduaviColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),

              // Tabs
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
                    Tab(text: 'Próximos Talleres'),
                    Tab(text: 'Talleres Comprados'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildUpcomingWorkshops(),
                    _buildPurchasedWorkshops(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingWorkshops() {
    // Simulamos talleres próximos (en una app real vendrían de una API)
    final upcomingWorkshops = [
      {
        'title': 'Estrategias para la Dislexia en el Aula',
        'instructor': 'Dra. María González',
        'date': '2025-10-15',
        'time': '10:00 AM',
        'duration': '3 horas',
        'price': '\$85',
        'level': 'Principiante',
        'participants': '15/20',
        'featured': true,
        'type': 'virtual',
        'location': 'Plataforma Zoom',
      },
      {
        'title': 'Terapia Cognitivo-Conductual para TDAH',
        'instructor': 'Psic. Carlos Ruiz',
        'date': '2025-10-18',
        'time': '2:00 PM',
        'duration': '4 horas',
        'price': '\$120',
        'level': 'Intermedio',
        'participants': '8/15',
        'featured': false,
        'type': 'presencial',
        'location': 'Centro Eduavi - Aula 201',
      },
      {
        'title': 'Apoyo Familiar en Discalculia',
        'instructor': 'Lic. Ana Martín',
        'date': '2025-10-22',
        'time': '11:00 AM',
        'duration': '2.5 horas',
        'price': '\$75',
        'level': 'Principiante',
        'participants': '12/25',
        'featured': false,
        'type': 'virtual',
        'location': 'Plataforma Microsoft Teams',
      },
      {
        'title': 'Neuroplasticidad y Dificultades de Aprendizaje',
        'instructor': 'Dr. Luis Castro',
        'date': '2025-10-25',
        'time': '9:00 AM',
        'duration': '5 horas',
        'price': '\$150',
        'level': 'Avanzado',
        'participants': '6/12',
        'featured': false,
        'type': 'presencial',
        'location': 'Centro Eduavi - Auditorio Principal',
      },
      {
        'title': 'Tecnologías Asistivas para TEA',
        'instructor': 'Ing. Sofia Vargas',
        'date': '2025-10-28',
        'time': '3:00 PM',
        'duration': '3.5 horas',
        'price': '\$95',
        'level': 'Intermedio',
        'participants': '10/18',
        'featured': false,
        'type': 'virtual',
        'location': 'Plataforma Google Meet',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: ListView.builder(
        itemCount: upcomingWorkshops.length,
        itemBuilder: (context, index) {
          final workshop = upcomingWorkshops[index];
          final isFeatured = workshop['featured'] as bool;

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: _buildWorkshopCard(workshop, isFeatured: isFeatured),
          );
        },
      ),
    );
  }

  Widget _buildPurchasedWorkshops() {
    // Simulamos talleres comprados (en una app real vendrían de una API)
    final purchasedWorkshops = [
      {
        'title': 'Intervención Temprana en Autismo',
        'instructor': 'Dra. Pedro Sánchez',
        'purchaseDate': '2025-09-15',
        'completedDate': '2025-09-28',
        'progress': 100,
        'duration': '6 horas',
        'certificate': true,
        'rating': 4.8,
        'type': 'virtual',
      },
      {
        'title': 'Evaluación de Dificultades Lectoras',
        'instructor': 'Lic. Laura Vega',
        'purchaseDate': '2025-09-20',
        'completedDate': null,
        'progress': 75,
        'duration': '4 horas',
        'certificate': false,
        'rating': null,
        'type': 'presencial',
      },
      {
        'title': 'Métodos Multisensoriales para Disgrafía',
        'instructor': 'Prof. Roberto Silva',
        'purchaseDate': '2025-08-10',
        'completedDate': '2025-08-25',
        'progress': 100,
        'duration': '3 horas',
        'certificate': true,
        'rating': 4.9,
        'type': 'virtual',
      },
      {
        'title': 'Coordinación Padres-Docentes en DEA',
        'instructor': 'Psic. Carmen López',
        'purchaseDate': '2025-07-22',
        'completedDate': '2025-08-05',
        'progress': 100,
        'duration': '2.5 horas',
        'certificate': true,
        'rating': 4.7,
        'type': 'presencial',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: ListView.builder(
        itemCount: purchasedWorkshops.length,
        itemBuilder: (context, index) {
          final workshop = purchasedWorkshops[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: _buildPurchasedWorkshopCard(workshop),
          );
        },
      ),
    );
  }

  Widget _buildWorkshopCard(Map<String, dynamic> workshop,
      {bool isFeatured = false}) {
    final levelColors = {
      'Principiante': EduaviColors.success,
      'Intermedio': EduaviColors.warning,
      'Avanzado': EduaviColors.red,
    };

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isFeatured
            ? Border.all(color: EduaviColors.primary, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isFeatured ? 0.1 : 0.05),
            blurRadius: isFeatured ? 12 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Featured badge and header
          if (isFeatured)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: EduaviColors.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.star,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'PRÓXIMO DESTACADO',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and level
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        workshop['title'],
                        style: TextStyle(
                          fontSize: isFeatured ? 20 : 18,
                          fontWeight: FontWeight.bold,
                          color: EduaviColors.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (levelColors[workshop['level']] ??
                                EduaviColors.textSecondary)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        workshop['level'],
                        style: TextStyle(
                          color: levelColors[workshop['level']] ??
                              EduaviColors.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Instructor
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 16,
                      color: EduaviColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Instructor: ${workshop['instructor']}',
                      style: const TextStyle(
                        color: EduaviColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Date and time
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: EduaviColors.blue.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: EduaviColors.blue,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${workshop['date']} • ${workshop['time']}',
                            style: const TextStyle(
                              color: EduaviColors.blue,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            workshop['duration'],
                            style: const TextStyle(
                              color: EduaviColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            workshop['type'] == 'virtual'
                                ? Icons.videocam
                                : Icons.location_on,
                            size: 16,
                            color: workshop['type'] == 'virtual'
                                ? EduaviColors.teal
                                : EduaviColors.red,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              workshop['location'],
                              style: TextStyle(
                                color: workshop['type'] == 'virtual'
                                    ? EduaviColors.teal
                                    : EduaviColors.red,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: (workshop['type'] == 'virtual'
                                      ? EduaviColors.teal
                                      : EduaviColors.red)
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              workshop['type'] == 'virtual'
                                  ? 'VIRTUAL'
                                  : 'PRESENCIAL',
                              style: TextStyle(
                                color: workshop['type'] == 'virtual'
                                    ? EduaviColors.teal
                                    : EduaviColors.red,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Participants and price
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.people_outline,
                          size: 16,
                          color: EduaviColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          workshop['participants'],
                          style: const TextStyle(
                            color: EduaviColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      workshop['price'],
                      style: TextStyle(
                        fontSize: isFeatured ? 24 : 20,
                        fontWeight: FontWeight.bold,
                        color: EduaviColors.primary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Action button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: Implementar inscripción a taller
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Inscribirte a: ${workshop['title']}'),
                          backgroundColor: EduaviColors.success,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isFeatured
                          ? EduaviColors.primary
                          : EduaviColors.primary.withOpacity(0.9),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Inscribirse',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: isFeatured ? 16 : 14,
                      ),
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

  Widget _buildPurchasedWorkshopCard(Map<String, dynamic> workshop) {
    final progress = workshop['progress'] as int;
    final isCompleted = progress == 100;
    final hasRating = workshop['rating'] != null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          // Title and status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  workshop['title'],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: EduaviColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? EduaviColors.success.withOpacity(0.1)
                      : EduaviColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isCompleted ? 'Completado' : 'En progreso',
                  style: TextStyle(
                    color: isCompleted
                        ? EduaviColors.success
                        : EduaviColors.warning,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Instructor, duration and type
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 16,
                color: EduaviColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  workshop['instructor'],
                  style: const TextStyle(
                    color: EduaviColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                workshop['type'] == 'virtual'
                    ? Icons.videocam
                    : Icons.location_on,
                size: 14,
                color: workshop['type'] == 'virtual'
                    ? EduaviColors.teal
                    : EduaviColors.red,
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (workshop['type'] == 'virtual'
                          ? EduaviColors.teal
                          : EduaviColors.red)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  workshop['type'] == 'virtual' ? 'Virtual' : 'Presencial',
                  style: TextStyle(
                    color: workshop['type'] == 'virtual'
                        ? EduaviColors.teal
                        : EduaviColors.red,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.access_time,
                size: 16,
                color: EduaviColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                workshop['duration'],
                style: const TextStyle(
                  color: EduaviColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Progress bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Progreso',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: EduaviColors.textPrimary,
                    ),
                  ),
                  Text(
                    '$progress%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isCompleted
                          ? EduaviColors.success
                          : EduaviColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progress / 100,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isCompleted ? EduaviColors.success : EduaviColors.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Rating and certificate (if completed)
          if (isCompleted) ...[
            Row(
              children: [
                if (workshop['certificate'] as bool) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: EduaviColors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified,
                          size: 14,
                          color: EduaviColors.teal,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Certificado',
                          style: TextStyle(
                            color: EduaviColors.teal,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (hasRating) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        size: 16,
                        color: Colors.amber.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        workshop['rating'].toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: EduaviColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Action button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // TODO: Implementar navegación al taller
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isCompleted
                        ? 'Revisar: ${workshop['title']}'
                        : 'Continuar: ${workshop['title']}'),
                    backgroundColor: EduaviColors.info,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted
                    ? EduaviColors.textSecondary
                    : EduaviColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                isCompleted ? 'Revisar' : 'Continuar',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

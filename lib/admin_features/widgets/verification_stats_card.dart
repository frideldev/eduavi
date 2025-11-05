import 'package:flutter/material.dart';
import '../../core/models/professional_verification.dart';
import '../../core/services/professional_verification_service.dart';

class VerificationStatsCard extends StatelessWidget {
  const VerificationStatsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, int>>(
      future: ProfessionalVerificationService.getVerificationStats(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Error al cargar estadísticas',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.red,
                    ),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('Cargando estadísticas...'),
                ],
              ),
            ),
          );
        }

        final stats = snapshot.data ?? {};

        return Card(
          elevation: 0,
          color: Colors.blue.shade50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.blue.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estadísticas de Verificación',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800,
                      ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Total
                    Expanded(
                      child: _buildStatItem(
                        context,
                        'Total',
                        stats['total'] ?? 0,
                        Icons.people,
                        Colors.blue.shade600,
                      ),
                    ),
                    // Pendientes
                    Expanded(
                      child: _buildStatItem(
                        context,
                        'Pendientes',
                        stats[VerificationStatus.pending.value] ?? 0,
                        Icons.pending,
                        Colors.orange.shade600,
                      ),
                    ),
                    // En revisión
                    Expanded(
                      child: _buildStatItem(
                        context,
                        'En Revisión',
                        stats[VerificationStatus.inReview.value] ?? 0,
                        Icons.search,
                        Colors.purple.shade600,
                      ),
                    ),
                    // Aprobados
                    Expanded(
                      child: _buildStatItem(
                        context,
                        'Aprobados',
                        stats[VerificationStatus.approved.value] ?? 0,
                        Icons.check_circle,
                        Colors.green.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class QuickStatsRow extends StatelessWidget {
  final Map<String, int> stats;

  const QuickStatsRow({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildQuickStat(
          context,
          'Pendientes',
          stats[VerificationStatus.pending.value] ?? 0,
          Colors.orange,
        ),
        const SizedBox(width: 16),
        _buildQuickStat(
          context,
          'Necesitan Atención',
          _calculateNeedingAttention(),
          Colors.red,
        ),
        const SizedBox(width: 16),
        _buildQuickStat(
          context,
          'Aprobados Hoy',
          stats['approved_today'] ?? 0,
          Colors.green,
        ),
      ],
    );
  }

  Widget _buildQuickStat(
    BuildContext context,
    String label,
    int count,
    Color color,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$count $label',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }

  int _calculateNeedingAttention() {
    // Lógica simplificada - en un caso real calcularías esto basado en fechas
    final pending = stats[VerificationStatus.pending.value] ?? 0;
    return (pending * 0.3).round(); // Aproximadamente 30% de los pendientes
  }
}

import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';

class ChatSuggestionsWidget extends StatelessWidget {
  final String userRole;
  final String? professionalSpecialty;
  final Function(String) onSuggestionTapped;
  final List<String> customSuggestions;

  const ChatSuggestionsWidget({
    super.key,
    required this.userRole,
    required this.onSuggestionTapped,
    this.professionalSpecialty,
    this.customSuggestions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final suggestions = _getSuggestions();
    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 8),
          _buildSuggestionChips(suggestions),
          const SizedBox(height: 12),
          _buildTopicCategories(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          Icons.lightbulb_outline,
          color: Colors.amber.shade600,
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          'Preguntas sugeridas:',
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestionChips(List<String> suggestions) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: suggestions.map((suggestion) {
        return _buildSuggestionChip(suggestion);
      }).toList(),
    );
  }

  Widget _buildSuggestionChip(String suggestion) {
    return InkWell(
      onTap: () => onSuggestionTapped(suggestion),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          suggestion,
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildTopicCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.topic_outlined,
              color: EduaviColors.primary,
              size: 14,
            ),
            const SizedBox(width: 6),
            Text(
              'Temas de ayuda:',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            _buildTopicChip('TDAH', Icons.psychology_outlined, () {
              onSuggestionTapped(
                  '¿Qué estrategias funcionan mejor para el TDAH?');
            }),
            _buildTopicChip('Autismo', Icons.favorite_outline, () {
              onSuggestionTapped(
                  '¿Cómo puedo apoyar a una persona con autismo?');
            }),
            _buildTopicChip('Aprendizaje', Icons.school_outlined, () {
              onSuggestionTapped(
                  '¿Qué hacer ante dificultades de aprendizaje?');
            }),
            if (userRole == 'professional')
              _buildTopicChip('EduAvi Pro', Icons.work_outline, () {
                onSuggestionTapped('¿Cómo optimizar mi trabajo en EduAvi?');
              }),
          ],
        ),
      ],
    );
  }

  Widget _buildTopicChip(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: EduaviColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: EduaviColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: EduaviColors.primary,
              size: 10,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: EduaviColors.primary,
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getSuggestions() {
    if (customSuggestions.isNotEmpty) {
      return customSuggestions;
    }

    switch (userRole) {
      case 'parent':
        return [
          '¿Cómo puedo ayudar a mi hijo con TDAH en casa?',
          '¿Qué señales indican posible autismo?',
          '¿Cómo establecer rutinas efectivas?',
          '¿Qué profesionales necesito consultar?',
          '¿Cómo usar los recursos de EduAvi?',
        ];

      case 'educator':
        return [
          '¿Cómo adaptar mi clase para estudiantes con TDAH?',
          '¿Qué estrategias funcionan con niños autistas?',
          '¿Cómo hacer evaluaciones diferenciadas?',
          '¿Cuándo derivar a un profesional?',
          '¿Qué recursos hay para educadores?',
        ];

      case 'professional':
        final specialty = professionalSpecialty?.toLowerCase() ?? '';
        if (specialty.contains('psicolog')) {
          return [
            '¿Cómo optimizar mis evaluaciones psicológicas?',
            '¿Qué protocolos usar para diagnóstico de TDAH?',
            '¿Cómo gestionar casos complejos de TEA?',
            '¿Qué formación continua está disponible?',
          ];
        } else if (specialty.contains('médic') ||
            specialty.contains('pediatr')) {
          return [
            '¿Cómo coordinar tratamientos multidisciplinarios?',
            '¿Qué medicamentos son más efectivos para TDAH?',
            '¿Cómo hacer seguimiento de pacientes?',
            '¿Qué recursos médicos tiene EduAvi?',
          ];
        } else {
          return [
            '¿Cómo optimizar mi sistema de citas?',
            '¿Qué talleres de formación están disponibles?',
            '¿Cómo acceder a protocolos de evaluación?',
            '¿Cómo gestionar casos complejos?',
          ];
        }

      default:
        return [
          '¿Cómo funciona EduAvi?',
          '¿Qué recursos están disponibles?',
          '¿Cómo contactar un profesional?',
        ];
    }
  }
}

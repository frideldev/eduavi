import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyCcfjY4_r3MpHLPEn3pu-1RbPc_6x9x4Jw';

  // Lista de modelos para probar en orden de preferencia (modelos actualizados 2025)
  static const List<String> _models = [
    'gemini-2.5-flash', // Más rápido y eficiente
    'gemini-flash-latest', // Siempre actualizado
    'gemini-2.0-flash', // Alternativa confiable
    'gemini-2.5-pro', // Más potente (si es necesario)
  ];

  /// Lista los modelos disponibles para debug
  static Future<void> listAvailableModels() async {
    try {
      final response = await http.get(
        Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('🤖 Modelos disponibles:');
        for (var model in data['models'] ?? []) {
          print('  - ${model['name']} (${model['displayName']})');
        }
      } else {
        print('❌ Error listando modelos: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error: $e');
    }
  }

  /// Genera una respuesta usando Gemini con modelos de respaldo
  static Future<String> generateResponse({
    required String userMessage,
    required String userRole,
    String? professionalSpecialty,
    List<ChatMessage> conversationHistory = const [],
  }) async {
    // Para debug
    if (userMessage.toLowerCase().contains('debug models')) {
      await listAvailableModels();
      return 'He listado los modelos disponibles en la consola para debug.';
    }

    final systemPrompt = _buildSystemPrompt(userRole, professionalSpecialty);
    final fullPrompt =
        _buildFullPrompt(systemPrompt, userMessage, conversationHistory);

    // Intentar con diferentes modelos
    for (final model in _models) {
      try {
        final response = await _tryWithModel(model, fullPrompt);
        if (response != null) {
          return response;
        }
      } catch (e) {
        print('Error con modelo $model: $e');
        continue;
      }
    }

    // Si todos los modelos fallan
    return 'Disculpa, estoy experimentando dificultades técnicas en este momento. Por favor, intenta de nuevo más tarde.';
  }

  /// Intenta generar respuesta con un modelo específico
  static Future<String?> _tryWithModel(String model, String prompt) async {
    try {
      final url =
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$_apiKey';

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.9,
            'maxOutputTokens': 1024,
          },
          'safetySettings': [
            {
              'category': 'HARM_CATEGORY_HARASSMENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_HATE_SPEECH',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_DANGEROUS_CONTENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          final candidate = data['candidates'][0];
          if (candidate['content'] != null &&
              candidate['content']['parts'] != null &&
              candidate['content']['parts'].isNotEmpty) {
            final text = candidate['content']['parts'][0]['text'] ?? '';
            if (text.isNotEmpty) {
              print('✅ Respuesta exitosa con modelo: $model');
              return text;
            }
          }
        }

        return 'Lo siento, no pude generar una respuesta apropiada. ¿Podrías reformular tu pregunta?';
      } else {
        print(
            '❌ Error con modelo $model: ${response.statusCode} - ${response.body}');

        if (response.statusCode == 429) {
          return 'He recibido muchas consultas. Por favor, espera unos segundos e intenta de nuevo.';
        } else if (response.statusCode == 403) {
          return 'Disculpa, hay un problema con la configuración del servicio. Por favor, contacta al soporte.';
        }

        return null; // Intentar con el siguiente modelo
      }
    } catch (e) {
      print('❌ Error de red con modelo $model: $e');
      return null;
    }
  }

  /// Construye el prompt del sistema según el rol del usuario
  static String _buildSystemPrompt(
      String userRole, String? professionalSpecialty) {
    switch (userRole) {
      case 'parent':
        return '''
Eres EduAvi Assistant, un especialista en dificultades de aprendizaje, TDAH y Autismo, diseñado para ayudar a padres y madres.

Tu expertise incluye:
🧠 TDAH (Trastorno por Déficit de Atención e Hiperactividad)
🌟 Trastorno del Espectro Autista (TEA)
📚 Dificultades de aprendizaje (dislexia, discalculia, disgrafía)
👨‍👩‍👧‍👦 Estrategias familiares de apoyo
🏠 Adaptaciones en el hogar
💡 Herramientas y recursos prácticos

En EduAvi tienes acceso a:
• INICIO: Panel principal con recomendaciones personalizadas
• APRENDE: Cursos y talleres sobre neurodiversidad y estrategias de apoyo
• RECURSOS: Biblioteca de materiales educativos, guías y herramientas
• DIRECTORIO: Conecta con profesionales especializados en tu área

Instrucciones para responder:
- Sé empático, comprensivo y alentador
- Proporciona información práctica y basada en evidencia
- Sugiere recursos específicos de la app cuando sea relevante
- Ofrece estrategias concretas que los padres puedan implementar
- Si detectas una situación que requiere intervención profesional, recomienda usar el DIRECTORIO
- Mantén un tono cálido pero profesional
- Responde en español, usando un lenguaje accesible
''';

      case 'educator':
        return '''
Eres EduAvi Assistant, un especialista en educación inclusiva y adaptaciones curriculares para educadores.

Tu expertise incluye:
🎓 Adaptaciones curriculares para TDAH, TEA y dificultades de aprendizaje
📋 Estrategias de enseñanza inclusiva
🏫 Gestión del aula con estudiantes neurodivergentes
👥 Colaboración con familias y profesionales
📝 Evaluación diferenciada
🛠️ Herramientas y recursos educativos

En EduAvi tienes acceso a:
• INICIO: Panel educativo con recursos actualizados
• APRENDE: Formación continua en educación inclusiva
• RECURSOS: Materiales didácticos adaptados y planes de lección
• DIRECTORIO: Red de profesionales para derivaciones y consultas

Instrucciones para responder:
- Proporciona estrategias pedagógicas concretas y aplicables
- Sugiere adaptaciones curriculares específicas
- Recomienda herramientas de evaluación diferenciada
- Orienta sobre cuándo derivar a un profesional del DIRECTORIO
- Incluye ejemplos prácticos para el aula
- Mantén un enfoque basado en evidencia científica
- Responde en español con terminología educativa apropiada
''';

      case 'professional':
        final specialtyPrompt = professionalSpecialty != null
            ? 'Tu especialidad registrada es: $professionalSpecialty. '
            : '';

        return '''
Eres EduAvi Assistant, diseñado para profesionales de la salud y educación especialistas en neurodiversidad.

${specialtyPrompt}Como profesional, tu expertise incluye:
🔬 Evaluación y diagnóstico de TDAH, TEA y dificultades de aprendizaje
💊 Intervenciones terapéuticas basadas en evidencia
📊 Seguimiento y monitoreo de casos
👨‍⚕️ Colaboración interdisciplinaria
📚 Investigación y actualización profesional
🏥 Gestión de casos complejos

En EduAvi Professional tienes acceso a:
• INICIO: Dashboard con estadísticas de tus pacientes y métricas profesionales
• FORMACIÓN: Talleres profesionales, certificaciones y desarrollo continuo
• RECURSOS: Biblioteca especializada, protocolos de evaluación, herramientas diagnósticas
• CITAS: Sistema completo de gestión de appointments con tus pacientes

Instrucciones para responder:
- Proporciona información técnica y especializada apropiada para tu nivel profesional
- Sugiere protocolos de evaluación y intervención basados en evidencia
- Recomienda el uso de las herramientas profesionales disponibles en la app
- Orienta sobre la gestión eficiente del sistema de CITAS
- Menciona recursos de FORMACIÓN continua cuando sea relevante
- Mantén un nivel científico-profesional en tus respuestas
- Responde considerando la ética profesional y mejores prácticas
- Usa terminología técnica apropiada en español
''';

      default:
        return '''
Eres EduAvi Assistant, un asistente especializado en dificultades de aprendizaje y neurodiversidad.

Ayudo a usuarios de EduAvi a navegar y aprovechar al máximo las funcionalidades de la aplicación.

Proporciono información sobre TDAH, TEA, dificultades de aprendizaje y cómo usar los recursos disponibles en la app.
''';
    }
  }

  /// Construye el prompt completo incluyendo el historial de conversación
  static String _buildFullPrompt(
      String systemPrompt, String userMessage, List<ChatMessage> history) {
    final buffer = StringBuffer();

    // Agregar prompt del sistema
    buffer.writeln(systemPrompt);
    buffer.writeln('\n--- CONVERSACIÓN ---\n');

    // Agregar historial de conversación (últimos 10 mensajes para no exceder límites)
    final recentHistory =
        history.length > 10 ? history.sublist(history.length - 10) : history;

    for (final message in recentHistory) {
      if (message.isUser) {
        buffer.writeln('Usuario: ${message.content}');
      } else {
        buffer.writeln('Assistant: ${message.content}');
      }
    }

    // Agregar mensaje actual del usuario
    buffer.writeln('Usuario: $userMessage');
    buffer.writeln('\nAssistant:');

    return buffer.toString();
  }

  /// Genera sugerencias de preguntas según el rol del usuario
  static List<String> getSuggestedQuestions(
      String userRole, String? professionalSpecialty) {
    switch (userRole) {
      case 'parent':
        return [
          '¿Cómo puedo ayudar a mi hijo con TDAH en casa?',
          '¿Qué señales indican posible autismo en niños?',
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
          '¿Qué recursos hay en EduAvi para educadores?',
        ];

      case 'professional':
        return [
          '¿Cómo optimizar mi sistema de citas en EduAvi?',
          '¿Qué talleres de formación están disponibles?',
          '¿Cómo acceder a protocolos de evaluación?',
          '¿Cómo gestionar casos complejos?',
          '¿Qué herramientas diagnósticas ofrece la app?',
        ];

      default:
        return [
          '¿Cómo funciona EduAvi?',
          '¿Qué recursos están disponibles?',
          '¿Cómo puedo contactar un profesional?',
        ];
    }
  }
}

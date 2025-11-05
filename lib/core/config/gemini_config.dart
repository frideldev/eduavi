class GeminiConfig {
  // Configuración de API
  static const String apiKey = 'AIzaSyCcfjY4_r3MpHLPEn3pu-1RbPc_6x9x4Jw';
  static const String baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  // Configuración de generación
  static const double temperature = 0.7;
  static const int topK = 40;
  static const double topP = 0.9;
  static const int maxOutputTokens = 1024;
  static const int maxHistoryMessages = 10;

  // Configuración de seguridad
  static const String harmCategoryHarassment = 'HARM_CATEGORY_HARASSMENT';
  static const String harmCategoryHateSpeech = 'HARM_CATEGORY_HATE_SPEECH';
  static const String harmCategorySexuallyExplicit =
      'HARM_CATEGORY_SEXUALLY_EXPLICIT';
  static const String harmCategoryDangerousContent =
      'HARM_CATEGORY_DANGEROUS_CONTENT';
  static const String safetyThreshold = 'BLOCK_MEDIUM_AND_ABOVE';

  // Mensajes de error personalizados
  static const Map<String, String> errorMessages = {
    'no_response':
        'Lo siento, no pude generar una respuesta apropiada. ¿Podrías reformular tu pregunta?',
    'rate_limit':
        'He recibido muchas consultas. Por favor, espera unos segundos e intenta de nuevo.',
    'forbidden':
        'Disculpa, hay un problema con la configuración del servicio. Por favor, contacta al soporte.',
    'general_error':
        'Estoy experimentando dificultades técnicas. Por favor, intenta de nuevo en unos momentos.',
    'network_error':
        'Ha ocurrido un error inesperado. Por favor, verifica tu conexión a internet e intenta nuevamente.',
  };

  // Configuración de UI
  static const Map<String, dynamic> uiConfig = {
    'chat_bubble_radius': 16.0,
    'avatar_size': 16.0,
    'message_spacing': 16.0,
    'input_height': 48.0,
    'loading_animation_duration': 1500,
  };

  // Límites de texto
  static const int maxMessageLength = 500;
  static const int maxDisplayedMessages = 50;

  // Configuración de especialidades para profesionales
  static const Map<String, List<String>> professionalSpecialties = {
    'Psicología': [
      'Psicología infantil',
      'Neuropsicología',
      'Psicología educativa',
      'Terapia familiar',
      'Psicología clínica'
    ],
    'Medicina': [
      'Pediatría',
      'Neurología infantil',
      'Psiquiatría infantil',
      'Medicina familiar'
    ],
    'Educación': [
      'Educación especial',
      'Pedagogía terapéutica',
      'Orientación educativa',
      'Psicopedagogía'
    ],
    'Terapias': [
      'Terapia ocupacional',
      'Fonoaudiología',
      'Fisioterapia infantil',
      'Terapia del lenguaje'
    ]
  };

  // Temas de conversación sugeridos por contexto
  static const Map<String, List<String>> conversationTopics = {
    'tdah': [
      'Estrategias de atención',
      'Rutinas y organización',
      'Manejo de hiperactividad',
      'Apoyo escolar',
      'Medicación y tratamiento'
    ],
    'tea': [
      'Comunicación social',
      'Rutinas y predictibilidad',
      'Sensibilidades sensoriales',
      'Habilidades sociales',
      'Intervención temprana'
    ],
    'dificultades_aprendizaje': [
      'Dislexia y lectoescritura',
      'Discalculia y matemáticas',
      'Disgrafía y escritura',
      'Memoria y concentración',
      'Técnicas de estudio'
    ]
  };
}

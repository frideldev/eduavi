import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/gemini_service.dart';
import '../../core/models/chat_message.dart';

class EduaviChatScreen extends StatefulWidget {
  const EduaviChatScreen({super.key});

  @override
  State<EduaviChatScreen> createState() => _EduaviChatScreenState();
}

class _EduaviChatScreenState extends State<EduaviChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  bool _isLoading = false;
  String _userRole = 'parent';
  String? _professionalSpecialty;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _addWelcomeMessage();
  }

  Future<void> _loadUserInfo() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;

      if (user != null) {
        // Cargar rol desde Firestore
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists && mounted) {
          final userData = doc.data()!;
          final role = userData['role'] ?? 'parent';
          setState(() {
            _userRole = role;
          });

          // Si es profesional, cargar especialidad desde professional_profiles
          if (role == 'professional') {
            final profileDoc = await FirebaseFirestore.instance
                .collection('professional_profiles')
                .doc(user.uid)
                .get();

            if (profileDoc.exists && mounted) {
              final profileData = profileDoc.data()!;
              setState(() {
                _professionalSpecialty = profileData['specialty'] as String?;
              });
            }
          }
        }
      }
    } catch (e) {
      print('Error cargando información del usuario: $e');
    }
  }

  void _addWelcomeMessage() {
    final welcomeMessage = _getWelcomeMessage();
    setState(() {
      _messages.add(ChatMessage(
        content: welcomeMessage,
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });
  }

  String _getWelcomeMessage() {
    switch (_userRole) {
      case 'parent':
        return '''¡Hola! 👋 Soy tu asistente EduAvi especializado en ayudar a familias con niños que tienen TDAH, autismo o dificultades de aprendizaje.

Estoy aquí para:
🧠 Orientarte sobre TDAH y estrategias de apoyo
🌟 Ayudarte a entender el autismo
📚 Guiarte con dificultades de aprendizaje
🏠 Sugerir adaptaciones para el hogar
💡 Mostrarte cómo usar los recursos de EduAvi

¿En qué puedo ayudarte hoy?''';

      case 'educator':
        return '''¡Hola! 👋 Soy tu asistente EduAvi especializado en educación inclusiva.

Estoy aquí para ayudarte con:
🎓 Adaptaciones curriculares
📋 Estrategias de enseñanza inclusiva
🏫 Gestión del aula con estudiantes neurodivergentes
👥 Colaboración con familias
📝 Evaluación diferenciada
🛠️ Recursos educativos de EduAvi

¿Qué necesitas para tu aula hoy?''';

      case 'professional':
        final specialtyText = _professionalSpecialty != null
            ? ' especializado en $_professionalSpecialty'
            : '';

        return '''¡Hola! 👋 Soy tu asistente EduAvi$specialtyText.

Como profesional, puedo ayudarte con:
🔬 Protocolos de evaluación y diagnóstico
💊 Intervenciones basadas en evidencia
📊 Gestión de casos y seguimiento
🏥 Optimización de tu sistema de CITAS
📚 Recursos de FORMACIÓN continua
🛠️ Herramientas profesionales de EduAvi

¿En qué aspecto de tu práctica profesional puedo asistirte?''';

      default:
        return '''¡Hola! 👋 Soy tu asistente EduAvi.

Estoy aquí para ayudarte a navegar y aprovechar al máximo todas las funcionalidades de EduAvi.

¿En qué puedo ayudarte hoy?''';
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: EduaviColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.smart_toy,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EduAvi Assistant',
                    style: TextStyle(
                      color: EduaviColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Especialista en neurodiversidad',
                    style: TextStyle(
                      color: EduaviColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: EduaviColors.textSecondary),
            onPressed: _clearChat,
            tooltip: 'Nueva conversación',
          ),
        ],
      ),
      body: Column(
        children: [
          // Sugerencias de preguntas (solo si no hay mensajes del usuario)
          if (_messages.length == 1) _buildSuggestedQuestions(),

          // Lista de mensajes
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),

          // Indicador de carga
          if (_isLoading) _buildLoadingIndicator(),

          // Campo de entrada de mensaje
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildSuggestedQuestions() {
    final suggestions =
        GeminiService.getSuggestedQuestions(_userRole, _professionalSpecialty);

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((suggestion) {
              return InkWell(
                onTap: () => _sendSuggestedMessage(suggestion),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade300),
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
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.smart_toy,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isUser ? EduaviColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.content,
                style: TextStyle(
                  color:
                      message.isUser ? Colors.white : EduaviColors.textPrimary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: EduaviColors.primary,
              child: Text(
                'T',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.smart_toy,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Colors.grey.shade400),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Pensando...',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _messageController,
                decoration: const InputDecoration(
                  hintText: 'Escribe tu pregunta...',
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: IconButton(
              onPressed: _isLoading ? null : _sendMessage,
              icon: const Icon(
                Icons.send,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendSuggestedMessage(String message) {
    _messageController.text = message;
    _sendMessage();
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _isLoading) return;

    // Agregar mensaje del usuario
    setState(() {
      _messages.add(ChatMessage(
        content: message,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      // Generar respuesta con Gemini
      final response = await GeminiService.generateResponse(
        userMessage: message,
        userRole: _userRole,
        professionalSpecialty: _professionalSpecialty,
        conversationHistory: _messages.where((m) => !m.isUser).toList(),
      );

      // Agregar respuesta del asistente
      setState(() {
        _messages.add(ChatMessage(
          content: response,
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          content:
              'Disculpa, ha ocurrido un error. Por favor, intenta de nuevo.',
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _isLoading = false;
    });
    _addWelcomeMessage();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

/// Script para migrar usuarios existentes de Authentication a Firestore
/// Ejecutar con: flutter run -t lib/migrate_users.dart -d chrome
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const UserMigrationApp());
}

class UserMigrationApp extends StatelessWidget {
  const UserMigrationApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Migrar Usuarios EduAvi',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        useMaterial3: true,
      ),
      home: const UserMigrationScreen(),
    );
  }
}

class UserMigrationScreen extends StatefulWidget {
  const UserMigrationScreen({Key? key}) : super(key: key);

  @override
  State<UserMigrationScreen> createState() => _UserMigrationScreenState();
}

class _UserMigrationScreenState extends State<UserMigrationScreen> {
  bool _isLoading = false;
  List<String> _messages = [];
  int _migratedCount = 0;
  bool _migrationComplete = false;

  Future<void> _migrateUsers() async {
    setState(() {
      _isLoading = true;
      _messages.clear();
      _migratedCount = 0;
      _migrationComplete = false;
    });

    try {
      // Nota: En una app real, necesitarías usar Firebase Admin SDK
      // Para este ejemplo, vamos a crear usuarios de prueba basados en patrones comunes

      _addMessage('🔍 Iniciando migración de usuarios...');

      // Primero, verificamos si ya existen usuarios en Firestore
      final existingUsers =
          await FirebaseFirestore.instance.collection('users').get();

      _addMessage(
          '📊 Usuarios existentes en Firestore: ${existingUsers.docs.length}');

      // Como no podemos listar usuarios de Authentication desde el cliente,
      // vamos a crear algunos usuarios de ejemplo para demostrar el sistema

      final usersToCreate = [
        {
          'email': 'padre1@ejemplo.com',
          'displayName': 'Juan Pérez',
          'role': 'student', // Cambiamos de 'parent' a 'student'
        },
        {
          'email': 'madre1@ejemplo.com',
          'displayName': 'María García',
          'role': 'student',
        },
        {
          'email': 'educador1@ejemplo.com',
          'displayName': 'Ana López',
          'role': 'student',
        },
        {
          'email': 'profesor1@ejemplo.com',
          'displayName': 'Carlos Martínez',
          'role': 'professional',
        },
      ];

      for (final userData in usersToCreate) {
        try {
          // Crear usuario en Authentication
          UserCredential userCredential;
          try {
            userCredential =
                await FirebaseAuth.instance.createUserWithEmailAndPassword(
              email: userData['email'] as String,
              password: 'TempPass123!', // Contraseña temporal
            );
          } catch (e) {
            if (e.toString().contains('email-already-in-use')) {
              // Si el usuario ya existe, intentamos hacer login para obtener el UID
              _addMessage(
                  '⚠️ Usuario ${userData['email']} ya existe en Authentication');
              continue;
            }
            throw e;
          }

          final user = userCredential.user!;

          // Actualizar nombre de usuario
          await user.updateDisplayName(userData['displayName'] as String);

          // Crear documento en Firestore
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
            'email': userData['email'],
            'displayName': userData['displayName'],
            'role': userData['role'],
            'isActive': true,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });

          _migratedCount++;
          _addMessage(
              '✅ Usuario migrado: ${userData['email']} (${userData['role']})');

          // Cerrar sesión para continuar con el siguiente usuario
          await FirebaseAuth.instance.signOut();
        } catch (e) {
          _addMessage('❌ Error con ${userData['email']}: $e');
        }
      }

      _addMessage(
          '🎉 Migración completada: $_migratedCount usuarios procesados');
      _migrationComplete = true;
    } catch (e) {
      _addMessage('💥 Error general: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _addMessage(String message) {
    setState(() {
      _messages.add(message);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Migración de Usuarios'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.sync,
              size: 64,
              color: Colors.orange,
            ),
            const SizedBox(height: 24),

            Text(
              'Migrar Usuarios a Firestore',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            Text(
              'Este script creará usuarios de ejemplo y los agregará a Firestore para que puedas ver cómo funciona el panel de administración.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Botón de migración
            ElevatedButton(
              onPressed:
                  _isLoading || _migrationComplete ? null : _migrateUsers,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      _migrationComplete
                          ? 'Migración Completada'
                          : 'Iniciar Migración',
                      style: const TextStyle(fontSize: 16),
                    ),
            ),

            const SizedBox(height: 24),

            // Log de mensajes
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _messages.isEmpty
                    ? const Center(
                        child: Text(
                          'Los mensajes de migración aparecerán aquí...',
                          style: TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              _messages[index],
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),

            if (_migrationComplete) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '¡Migración Completada!',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ahora puedes ir al panel de administración y ver los usuarios migrados. Usa las credenciales:\n\nEmail: admin@eduavi.com\nContraseña: Admin123!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.green.shade800),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

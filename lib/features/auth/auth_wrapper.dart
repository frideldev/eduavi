import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/providers/auth_provider.dart';
import 'screens/login_screen.dart';
import '../home/home_screen.dart';
import '../../professional_features/professional_home_screen.dart';

/// Wrapper que maneja la navegación según el estado de autenticación
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Si no está autenticado, mostrar la pantalla de login
        if (!authProvider.isAuthenticated || authProvider.user == null) {
          // Limpiar navegación y forzar pantalla de login
          return const LoginScreen();
        }

        // Si está autenticado, verificar el rol del usuario
        // Usamos StreamBuilder para reaccionar en tiempo real a cambios
        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(authProvider.user!.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError ||
                !snapshot.hasData ||
                !snapshot.data!.exists) {
              // Si hay error o no existe el documento, crear uno por defecto
              return const HomeScreen(); // Por defecto para parent/educator
            }

            final userData = snapshot.data!.data() as Map<String, dynamic>;
            final userRole = userData['role'] as String? ?? 'parent';

            // Redireccionar según el rol
            switch (userRole) {
              case 'professional':
                return const ProfessionalHomeScreen();
              case 'admin':
                // Los admins solo acceden por web, redireccionar a home normal
                return const HomeScreen();
              case 'parent':
              case 'educator':
              default:
                return const HomeScreen();
            }
          },
        );
      },
    );
  }
}

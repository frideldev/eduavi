import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/admin_auth_provider.dart';
import '../../admin_features/auth/admin_login_screen.dart';
import '../../admin_features/dashboard/admin_dashboard_screen.dart';
import '../../admin_features/users/admin_users_screen.dart';
import '../../admin_features/role_requests/admin_role_requests_screen.dart';
import '../../admin_features/professional_verification/admin_professional_verification_screen.dart';
import '../../admin_features/layout/admin_layout_screen.dart';

class AdminRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/admin/login',
    redirect: (BuildContext context, GoRouterState state) {
      final authProvider =
          Provider.of<AdminAuthProvider>(context, listen: false);
      final bool isAuthenticated = authProvider.isAuthenticated;
      final bool isLoginRoute = state.matchedLocation == '/admin/login';

      // Si no está autenticado y no está en login, redirigir a login
      if (!isAuthenticated && !isLoginRoute) {
        return '/admin/login';
      }

      // Si está autenticado y está en login, redirigir a dashboard
      if (isAuthenticated && isLoginRoute) {
        return '/admin/dashboard';
      }

      // No redirigir
      return null;
    },
    routes: [
      // Ruta de login
      GoRoute(
        path: '/admin/login',
        name: 'admin-login',
        builder: (BuildContext context, GoRouterState state) {
          return const AdminLoginScreen();
        },
      ),

      // Rutas protegidas con layout de admin
      ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) {
          return AdminLayoutScreen(child: child);
        },
        routes: [
          // Dashboard
          GoRoute(
            path: '/admin/dashboard',
            name: 'admin-dashboard',
            builder: (BuildContext context, GoRouterState state) {
              return const AdminDashboardScreen();
            },
          ),

          // Usuarios
          GoRoute(
            path: '/admin/users',
            name: 'admin-users',
            builder: (BuildContext context, GoRouterState state) {
              return const AdminUsersScreen();
            },
          ),

          // Solicitudes de cambio de rol
          GoRoute(
            path: '/admin/role-requests',
            name: 'admin-role-requests',
            builder: (BuildContext context, GoRouterState state) {
              return const AdminRoleRequestsScreen();
            },
          ),

          // Verificación de profesionales
          GoRoute(
            path: '/admin/professional-verification',
            name: 'admin-professional-verification',
            builder: (BuildContext context, GoRouterState state) {
              return const AdminProfessionalVerificationScreen();
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error 404',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Página no encontrada: ${state.matchedLocation}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/admin/dashboard'),
              child: const Text('Ir al Dashboard'),
            ),
          ],
        ),
      ),
    ),
  );
}

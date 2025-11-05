import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/admin_user_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/services/professional_verification_service.dart';
import '../../core/utils/verification_sample_data.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, int> _verificationStats = {};
  bool _isLoadingStats = true;
  bool _isCreatingSampleData = false;

  @override
  void initState() {
    super.initState();
    // Cargar datos del dashboard al inicializar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminUserProvider>().fetchUsers();
      context.read<AdminUserProvider>().fetchRoleRequests();
      _loadVerificationStats();
    });
  }

  Future<void> _loadVerificationStats() async {
    try {
      final stats =
          await ProfessionalVerificationService.getVerificationStats();
      setState(() {
        _verificationStats = stats;
        _isLoadingStats = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingStats = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cargando estadísticas: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _createSampleData() async {
    setState(() {
      _isCreatingSampleData = true;
    });

    try {
      await VerificationSampleData.createSampleVerifications();
      await _loadVerificationStats(); // Recargar estadísticas

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Datos de ejemplo creados exitosamente!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creando datos de ejemplo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isCreatingSampleData = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administración - EduAvi'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () async {
              await context.read<AdminAuthProvider>().signOut();
              if (context.mounted) {
                context.go('/admin/login');
              }
            },
          ),
        ],
      ),
      body: Consumer<AdminUserProvider>(
        builder: (context, userProvider, child) {
          if (userProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final totalUsers = userProvider.users.length;
          final professionalUsers = userProvider.users
              .where((user) => user.role == 'professional')
              .length;
          final pendingRequests = userProvider.roleRequests
              .where((request) => request.status == 'pending')
              .length;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Encabezado
                Text(
                  'Dashboard Administrativo',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Gestiona usuarios y solicitudes de cambio de rol',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 32),

                // Tarjetas de estadísticas
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 3,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                    childAspectRatio: 1.2,
                    children: [
                      _buildStatCard(
                        context: context,
                        title: 'Total de Usuarios',
                        value: totalUsers.toString(),
                        icon: Icons.people,
                        color: Colors.blue,
                        onTap: () => context.go('/admin/users'),
                      ),
                      _buildStatCard(
                        context: context,
                        title: 'Profesionales',
                        value: professionalUsers.toString(),
                        icon: Icons.school,
                        color: Colors.green,
                        onTap: () => context.go('/admin/users'),
                      ),
                      _buildStatCard(
                        context: context,
                        title: 'Verificaciones',
                        value: _isLoadingStats
                            ? '...'
                            : (_verificationStats['total'] ?? 0).toString(),
                        icon: Icons.verified_user,
                        color: Colors.purple,
                        onTap: () =>
                            context.go('/admin/professional-verification'),
                      ),
                      _buildStatCard(
                        context: context,
                        title: 'Pendientes Verificación',
                        value: _isLoadingStats
                            ? '...'
                            : (_verificationStats['pending'] ?? 0).toString(),
                        icon: Icons.pending,
                        color: Colors.orange,
                        onTap: () =>
                            context.go('/admin/professional-verification'),
                      ),
                      _buildStatCard(
                        context: context,
                        title: 'Solicitudes de Rol',
                        value: pendingRequests.toString(),
                        icon: Icons.pending_actions,
                        color: Colors.red,
                        onTap: () => context.go('/admin/role-requests'),
                      ),
                      _buildActionCard(
                        context: context,
                        title: 'Datos de Ejemplo',
                        subtitle: 'Crear verificaciones',
                        icon: Icons.data_saver_on,
                        color: Colors.teal,
                        isLoading: _isCreatingSampleData,
                        onTap: _createSampleData,
                      ),
                    ],
                  ),
                ),

                // Accesos rápidos
                const SizedBox(height: 32),
                Text(
                  'Accesos Rápidos',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionButton(
                        context: context,
                        title: 'Gestionar Usuarios',
                        subtitle: 'Ver y editar usuarios',
                        icon: Icons.manage_accounts,
                        onTap: () => context.go('/admin/users'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildQuickActionButton(
                        context: context,
                        title: 'Verificar Profesionales',
                        subtitle: 'Revisar documentos y aprobar',
                        icon: Icons.verified_user,
                        onTap: () =>
                            context.go('/admin/professional-verification'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildQuickActionButton(
                        context: context,
                        title: 'Revisar Solicitudes',
                        subtitle: 'Aprobar cambios de rol',
                        icon: Icons.approval,
                        onTap: () => context.go('/admin/role-requests'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 16),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    color: color,
                    strokeWidth: 3,
                  ),
                )
              else
                Icon(
                  icon,
                  size: 48,
                  color: color,
                ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(
                icon,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

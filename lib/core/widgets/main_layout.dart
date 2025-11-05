import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/logo.dart';
import '../services/role_request_service.dart';
import '../services/profile_completion_service.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/chat/eduavi_chat_screen.dart';
import '../../professional_features/professional_home_screen.dart';
import '../../professional_features/professional_learn_screen.dart';
import '../../professional_features/professional_resources_screen.dart';
import '../../professional_features/professional_network_screen.dart';
import '../../professional_features/professional_profile_screen.dart';
import '../../features/settings/settings_screen.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  final int currentIndex;

  const MainLayout({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Estado del usuario actual
  String _currentUserRole = 'parent'; // 'parent', 'educator' o 'professional'
  bool _hasActiveroleRequest = false; // Si hay una solicitud pendiente
  bool _hasCompleteProfile = true; // Si el perfil profesional está completo

  @override
  void initState() {
    super.initState();
    _loadUserRole();
    _checkPendingRoleRequests();
    _checkProfileCompletion();
  }

  /// Cargar el rol actual del usuario desde Firestore
  Future<void> _loadUserRole() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;

      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists && mounted) {
          final userData = doc.data()!;
          final role = userData['role'] ?? 'parent';

          setState(() {
            _currentUserRole = role;
          });

          // Si es profesional, verificar el estado del perfil
          if (role == 'professional') {
            _checkProfileCompletion();
          }
        }
      }
    } catch (e) {
      print('Error cargando rol del usuario: $e');
    }
  }

  /// 🔥 VERIFICAR SOLICITUDES PENDIENTES AL INICIAR
  Future<void> _checkPendingRoleRequests() async {
    try {
      final hasActive = await RoleRequestService.hasActiveroleRequest();
      if (mounted) {
        setState(() {
          _hasActiveroleRequest = hasActive;
        });
      }
    } catch (e) {
      print('Error verificando solicitudes pendientes: $e');
    }
  }

  /// 📋 VERIFICAR SI EL PERFIL PROFESIONAL ESTÁ COMPLETO
  Future<void> _checkProfileCompletion() async {
    // Solo verificar para profesionales
    if (_currentUserRole != 'professional') return;

    try {
      final isComplete =
          await ProfileCompletionService.hasCompleteProfileCached();
      if (mounted) {
        setState(() {
          _hasCompleteProfile = isComplete;
        });
      }
    } catch (e) {
      print('Error verificando completitud del perfil: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: _buildAppBar(),
      body: widget.child,
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      leading: const SizedBox(), // Remover el botón de menú predeterminado
      title: const Text(
        'Eduavi',
        style: TextStyle(
          color: EduaviColors.buttonPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      centerTitle: true,
      actions: [
        _buildUserMenu(),
      ],
    );
  }

  Widget _buildUserMenu() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;

        return Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: PopupMenuButton<String>(
            offset: const Offset(0, 45),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            color: Colors.white,
            elevation: 8,
            child: CircleAvatar(
              radius: 18,
              backgroundColor: EduaviColors.primary,
              backgroundImage:
                  user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
              child: user?.photoURL == null
                  ? Text(
                      user?.displayName?.isNotEmpty == true
                          ? user!.displayName![0].toUpperCase()
                          : user?.email?[0].toUpperCase() ?? 'U',
                      style: const TextStyle(
                        color: EduaviColors.textOnPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            itemBuilder: (BuildContext context) => [
              // Header simplificado
              PopupMenuItem<String>(
                enabled: false,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.grey.shade100,
                            backgroundImage: user?.photoURL != null
                                ? NetworkImage(user!.photoURL!)
                                : null,
                            child: user?.photoURL == null
                                ? Text(
                                    user?.displayName?.isNotEmpty == true
                                        ? user!.displayName![0].toUpperCase()
                                        : user?.email?[0].toUpperCase() ?? 'U',
                                    style: const TextStyle(
                                      color: EduaviColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.displayName ?? 'Usuario',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: EduaviColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user?.email ?? '',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: EduaviColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Indicador de rol minimalista
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getRoleIcon(),
                              color: Colors.grey.shade600,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _getRoleDisplayName(),
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Indicador de solicitud pendiente simple
                      if (_hasActiveroleRequest) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule,
                                color: Colors.amber.shade700,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Solicitud pendiente',
                                style: TextStyle(
                                  color: Colors.amber.shade700,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // Verificación de email simple
                      if (user?.emailVerified == false) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.email_outlined,
                                color: Colors.red.shade600,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Email no verificado',
                                style: TextStyle(
                                  color: Colors.red.shade600,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // Separador simple
                      const SizedBox(height: 12),
                      Container(
                        height: 1,
                        color: Colors.grey.shade200,
                      ),
                    ],
                  ),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'profile',
                child: ListTile(
                  leading: Icon(
                    Icons.person_outline,
                    color: EduaviColors.textPrimary,
                    size: 20,
                  ),
                  title: Text(
                    'Mi Perfil',
                    style: TextStyle(
                      color: EduaviColors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
              ),
              // Opción para solicitar cambio de rol (solo para roles parent/educator)
              if (!_hasActiveroleRequest &&
                  (_currentUserRole == 'parent' ||
                      _currentUserRole == 'educator'))
                PopupMenuItem<String>(
                  value: 'request_role_change',
                  child: ListTile(
                    leading: const Icon(
                      Icons.medical_services,
                      color: EduaviColors.primary,
                      size: 20,
                    ),
                    title: const Text(
                      'Solicitar ser Profesional',
                      style: TextStyle(
                        color: EduaviColors.primary,
                        fontSize: 14,
                      ),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  ),
                ),
              // Mostrar estado de solicitud pendiente
              if (_hasActiveroleRequest)
                const PopupMenuItem<String>(
                  value: 'cancel_role_request',
                  child: ListTile(
                    leading: Icon(
                      Icons.cancel_outlined,
                      color: Colors.orange,
                      size: 20,
                    ),
                    title: Text(
                      'Cancelar solicitud',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 14,
                      ),
                    ),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  ),
                ),
              const PopupMenuItem<String>(
                value: 'settings',
                child: ListTile(
                  leading: Icon(
                    Icons.settings_outlined,
                    color: EduaviColors.textPrimary,
                    size: 20,
                  ),
                  title: Text(
                    'Configuración',
                    style: TextStyle(
                      color: EduaviColors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: ListTile(
                  leading: Icon(
                    Icons.logout,
                    color: Colors.red,
                    size: 20,
                  ),
                  title: Text(
                    'Cerrar Sesión',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                    ),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
              ),
            ],
            onSelected: (String value) {
              _handleMenuAction(value);
            },
          ),
        );
      },
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      color: Colors.white,
      elevation: 8,
      child: SizedBox(
        height: 65,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: _buildBottomNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: 'Inicio',
                index: 0,
              ),
            ),
            Expanded(
              child: _buildBottomNavItem(
                icon: _currentUserRole == 'professional'
                    ? Icons.psychology_outlined
                    : Icons.school_outlined,
                activeIcon: _currentUserRole == 'professional'
                    ? Icons.psychology
                    : Icons.school,
                label: _currentUserRole == 'professional'
                    ? 'Formación'
                    : 'Aprende',
                index: 1,
              ),
            ),
            const SizedBox(width: 40), // Espacio para el FAB
            Expanded(
              child: _buildBottomNavItem(
                icon: _currentUserRole == 'professional'
                    ? Icons.medical_services_outlined
                    : Icons.library_books_outlined,
                activeIcon: _currentUserRole == 'professional'
                    ? Icons.medical_services
                    : Icons.library_books,
                label: 'Recursos',
                index: 2,
              ),
            ),
            Expanded(
              child: _buildBottomNavItem(
                icon: _currentUserRole == 'professional'
                    ? Icons.group_outlined
                    : Icons.people_outline,
                activeIcon: _currentUserRole == 'professional'
                    ? Icons.group
                    : Icons.people,
                label:
                    _currentUserRole == 'professional' ? 'Citas' : 'Director..',
                index: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final isActive = widget.currentIndex == index;
    final isBlocked = _isNavItemBlocked(index);

    return InkWell(
      onTap: isBlocked
          ? () => _showProfileIncompleteMessage()
          : () => _onNavItemTapped(index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  color: isBlocked
                      ? Colors.grey.shade400
                      : (isActive
                          ? EduaviColors.primary
                          : EduaviColors.textSecondary),
                  size: 22,
                ),
                if (isBlocked)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade600,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.lock,
                        color: Colors.white,
                        size: 8,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: isBlocked
                      ? Colors.grey.shade400
                      : (isActive
                          ? EduaviColors.primary
                          : EduaviColors.textSecondary),
                  fontSize: 9,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  height: 1.0,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    final isBlocked = _isFABBlocked();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isBlocked
              ? [Colors.grey.shade300, Colors.grey.shade400]
              : [
                  const Color(0xFF4CAF50), // Verde más claro
                  const Color(0xFF2E7D32), // Verde más oscuro
                ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: isBlocked
                ? Colors.grey.withValues(alpha: 0.2)
                : const Color(0xFF4CAF50).withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          FloatingActionButton(
            onPressed: isBlocked
                ? () => _showProfileIncompleteMessage()
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EduaviChatScreen(),
                      ),
                    );
                  },
            backgroundColor: Colors.white,
            foregroundColor:
                isBlocked ? Colors.grey.shade600 : const Color(0xFF2E7D32),
            elevation: 0,
            child: Stack(
              children: [
                EduaviLogo(
                  size: 24,
                  backgroundColor: isBlocked ? Colors.grey.shade600 : null,
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: isBlocked ? Colors.grey.shade400 : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.chat_bubble_outline,
                      color: isBlocked
                          ? Colors.grey.shade600
                          : const Color(0xFF2E7D32),
                      size: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isBlocked)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.orange.shade600,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.lock,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _onNavItemTapped(int index) {
    if (index == widget.currentIndex) return;

    // Navegación diferente para profesionales
    if (_currentUserRole == 'professional') {
      _navigateToProfessionalPage(index);
    } else {
      _navigateToRegularPage(index);
    }
  }

  void _navigateToProfessionalPage(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => const ProfessionalHomeScreen()),
        );
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => const ProfessionalLearnScreen()),
        );
        break;
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => const ProfessionalResourcesScreen()),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => const ProfessionalAppointmentsScreen()),
        );
        break;
    }
  }

  void _navigateToRegularPage(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/learn');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/resources');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/experts');
        break;
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'profile':
        if (_currentUserRole == 'professional') {
          // Navegar al perfil profesional
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ProfessionalProfileScreen(),
            ),
          );
        } else {
          // Navegar al perfil general
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ProfileScreen(),
            ),
          );
        }
        break;
      case 'request_role_change':
        _showRoleChangeRequestDialog();
        break;
      case 'cancel_role_request':
        _showCancelRoleRequestDialog();
        break;
      case 'settings':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const SettingsScreen(),
          ),
        );
        break;
      case 'logout':
        _showLogoutDialog();
        break;
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            '¿Cerrar Sesión?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: EduaviColors.textPrimary,
            ),
          ),
          content: const Text(
            '¿Estás seguro de que quieres cerrar sesión?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: EduaviColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final authProvider =
                    Provider.of<AuthProvider>(context, listen: false);
                await authProvider.signOut();

                // Navegar al login limpiando toda la pila de navegación
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/auth',
                    (route) => false,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: EduaviColors.error,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showRoleChangeRequestDialog() {
    // Solo permitir solicitar ser profesional desde parent/educator
    const targetRole = 'Profesional';
    const targetRoleValue = 'professional';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                Icons.swap_horiz,
                color: _currentUserRole == 'professional'
                    ? EduaviColors.teal
                    : EduaviColors.blue,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Solicitar Cambio de Rol',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¿Deseas solicitar cambiar tu rol a $targetRole?',
                style: const TextStyle(
                  fontSize: 16,
                  color: EduaviColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: EduaviColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: EduaviColors.info.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: EduaviColors.info,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Información importante:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: EduaviColors.info,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• Esta solicitud será revisada por un administrador\n'
                      '• El proceso puede tomar 24-48 horas\n'
                      '• Recibirás una notificación con la respuesta\n'
                      '• Podrás cancelar la solicitud en cualquier momento',
                      style: TextStyle(
                        fontSize: 11,
                        color: EduaviColors.info,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'Cancelar',
                style: TextStyle(color: EduaviColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _submitRoleChangeRequest(targetRoleValue);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _currentUserRole == 'professional'
                    ? EduaviColors.blue
                    : EduaviColors.teal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Enviar Solicitud',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showCancelRoleRequestDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.cancel_outlined,
                color: EduaviColors.warning,
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                'Cancelar Solicitud',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: const Text(
            '¿Estás seguro de que quieres cancelar tu solicitud de cambio de rol?',
            style: TextStyle(
              fontSize: 16,
              color: EduaviColors.textPrimary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'No, mantener',
                style: TextStyle(color: EduaviColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _cancelRoleChangeRequest();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: EduaviColors.warning,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Sí, cancelar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitRoleChangeRequest(String targetRole) async {
    try {
      // Mostrar indicador de carga
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // 🔥 CREAR SOLICITUD EN FIREBASE
      final success = await RoleRequestService.createRoleRequest(
        requestedRole: targetRole,
        reason: 'Solicitud de cambio de rol desde la aplicación móvil',
      );

      // Cerrar indicador de carga
      if (mounted) Navigator.of(context).pop();

      if (success) {
        // Actualizar estado local
        setState(() {
          _hasActiveroleRequest = true;
        });

        // Mostrar mensaje de éxito
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '✅ Solicitud enviada exitosamente.\nEl administrador la revisará en 24-48 horas.',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              backgroundColor: EduaviColors.success,
              duration: const Duration(seconds: 5),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          );
        }
      } else {
        // Mostrar mensaje de error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '❌ Error al enviar la solicitud.\nPor favor, inténtalo de nuevo.',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              backgroundColor: EduaviColors.error,
              duration: const Duration(seconds: 4),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          );
        }
      }
    } catch (e) {
      // Cerrar indicador de carga si está abierto
      if (mounted) Navigator.of(context).pop();

      // Mostrar error específico
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: EduaviColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _cancelRoleChangeRequest() async {
    try {
      // Mostrar indicador de carga
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // 🔥 CANCELAR SOLICITUD EN FIREBASE
      final success = await RoleRequestService.cancelPendingRequest();

      // Cerrar indicador de carga
      if (mounted) Navigator.of(context).pop();

      if (success) {
        // Actualizar estado local
        setState(() {
          _hasActiveroleRequest = false;
        });

        // Mostrar mensaje de éxito
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.info, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  const Text(
                    '✅ Solicitud cancelada exitosamente',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
              backgroundColor: EduaviColors.info,
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          );
        }
      } else {
        // Mostrar mensaje de error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('❌ Error al cancelar la solicitud'),
              backgroundColor: EduaviColors.error,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      // Cerrar indicador de carga si está abierto
      if (mounted) Navigator.of(context).pop();

      // Mostrar error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: EduaviColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Obtiene el icono correspondiente al rol del usuario
  IconData _getRoleIcon() {
    switch (_currentUserRole) {
      case 'professional':
        return Icons.medical_services;
      case 'educator':
        return Icons.school;
      case 'parent':
        return Icons.family_restroom;
      case 'admin':
        return Icons.admin_panel_settings;
      default:
        return Icons.person;
    }
  }

  /// Obtiene el nombre para mostrar del rol del usuario
  String _getRoleDisplayName() {
    switch (_currentUserRole) {
      case 'professional':
        return 'Profesional';
      case 'educator':
        return 'Educador';
      case 'parent':
        return 'Padre/Madre';
      case 'admin':
        return 'Administrador';
      default:
        return 'Usuario';
    }
  }

  /// 🔒 DETERMINA SI UN ELEMENTO DEL MENÚ DEBE ESTAR BLOQUEADO
  bool _isNavItemBlocked(int index) {
    // Solo aplicar bloqueo a profesionales con perfil incompleto
    if (_currentUserRole != 'professional' || _hasCompleteProfile) {
      return false;
    }

    // Permitir siempre el home (index 0) para que puedan completar el perfil
    if (index == 0) return false;

    // Bloquear todas las demás opciones
    return true;
  }

  /// 🔒 DETERMINA SI EL FAB DEBE ESTAR BLOQUEADO
  bool _isFABBlocked() {
    // Solo aplicar bloqueo a profesionales con perfil incompleto
    return _currentUserRole == 'professional' && !_hasCompleteProfile;
  }

  /// 💬 MUESTRA MENSAJE DE PERFIL INCOMPLETO
  void _showProfileIncompleteMessage() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.lock_outline,
                  color: Colors.orange.shade600,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Perfil Incompleto',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Para acceder a todas las funcionalidades de EduAvi, necesitas completar tu perfil profesional.',
                style: TextStyle(fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue.shade600,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Un perfil completo te permite recibir solicitudes de padres y educadores.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancelar',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfessionalProfileScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Completar Perfil'),
            ),
          ],
        );
      },
    );
  }
}

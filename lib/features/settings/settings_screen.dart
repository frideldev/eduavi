import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/providers/auth_provider.dart' as app_auth;
import '../../core/theme/colors.dart';
import '../../core/widgets/main_layout.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _currentUserRole = 'parent';
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists && mounted) {
          final userData = doc.data()!;
          setState(() {
            _currentUserRole = userData['role'] ?? 'parent';
            _notificationsEnabled = userData['notificationsEnabled'] ?? true;
            _emailNotifications = userData['emailNotifications'] ?? true;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentIndex: -1,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Configuración'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildUserInfoSection(),
                    const SizedBox(height: 24),
                    _buildNotificationSection(),
                    const SizedBox(height: 24),
                    _buildAccountSection(),
                    const SizedBox(height: 24),
                    _buildSupportSection(),
                    const SizedBox(height: 24),
                    _buildDangerZoneSection(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildUserInfoSection() {
    return Consumer<app_auth.AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;

        return _buildSection(
          title: 'Información de la Cuenta',
          icon: Icons.person_outline,
          children: [
            _buildInfoTile(
              title: 'Nombre',
              value: user?.displayName ?? 'No establecido',
              icon: Icons.badge_outlined,
              onTap: () =>
                  _showEditDialog('name', 'Nombre', user?.displayName ?? ''),
            ),
            _buildInfoTile(
              title: 'Email',
              value: user?.email ?? '',
              icon: Icons.email_outlined,
              onTap: null, // No editable por seguridad
            ),
            _buildInfoTile(
              title: 'Rol',
              value: _getRoleDisplayName(),
              icon: _getRoleIcon(),
              onTap: null,
            ),
            _buildInfoTile(
              title: 'Estado de verificación',
              value:
                  user?.emailVerified == true ? 'Verificado' : 'No verificado',
              icon: user?.emailVerified == true
                  ? Icons.verified
                  : Icons.warning_amber,
              iconColor:
                  user?.emailVerified == true ? Colors.green : Colors.orange,
              onTap: user?.emailVerified == false
                  ? _resendVerificationEmail
                  : null,
              actionText: user?.emailVerified == false ? 'Reenviar' : null,
            ),
          ],
        );
      },
    );
  }

  Widget _buildNotificationSection() {
    return _buildSection(
      title: 'Notificaciones',
      icon: Icons.notifications_outlined,
      children: [
        _buildSwitchTile(
          title: 'Notificaciones push',
          subtitle: 'Recibir notificaciones en tu dispositivo',
          value: _notificationsEnabled,
          onChanged: (value) =>
              _updateNotificationSetting('notificationsEnabled', value),
        ),
        _buildSwitchTile(
          title: 'Notificaciones por email',
          subtitle: 'Recibir notificaciones por correo electrónico',
          value: _emailNotifications,
          onChanged: (value) =>
              _updateNotificationSetting('emailNotifications', value),
        ),
      ],
    );
  }

  Widget _buildAccountSection() {
    return _buildSection(
      title: 'Cuenta',
      icon: Icons.security_outlined,
      children: [
        _buildActionTile(
          title: 'Cambiar contraseña',
          icon: Icons.lock_outline,
          onTap: _changePassword,
        ),
        if (_currentUserRole == 'professional') ...[
          _buildActionTile(
            title: 'Gestionar perfil profesional',
            icon: Icons.medical_services_outlined,
            onTap: _manageProfessionalProfile,
          ),
        ],
        _buildActionTile(
          title: 'Privacidad y datos',
          icon: Icons.privacy_tip_outlined,
          onTap: _showPrivacyInfo,
        ),
      ],
    );
  }

  Widget _buildSupportSection() {
    return _buildSection(
      title: 'Soporte y Ayuda',
      icon: Icons.help_outline,
      children: [
        _buildActionTile(
          title: 'Centro de ayuda',
          icon: Icons.help_center_outlined,
          onTap: _openHelpCenter,
        ),
        _buildActionTile(
          title: 'Contactar soporte',
          icon: Icons.support_agent_outlined,
          onTap: _contactSupport,
        ),
        _buildActionTile(
          title: 'Términos y condiciones',
          icon: Icons.description_outlined,
          onTap: _showTermsAndConditions,
        ),
        _buildActionTile(
          title: 'Acerca de Eduavi',
          icon: Icons.info_outlined,
          onTap: _showAboutApp,
        ),
      ],
    );
  }

  Widget _buildDangerZoneSection() {
    return _buildSection(
      title: 'Zona de Peligro',
      icon: Icons.warning_outlined,
      iconColor: Colors.red,
      titleColor: Colors.red,
      children: [
        _buildActionTile(
          title: 'Eliminar cuenta',
          subtitle: 'Esta acción no se puede deshacer',
          icon: Icons.delete_forever_outlined,
          iconColor: Colors.red,
          titleColor: Colors.red,
          onTap: _showDeleteAccountDialog,
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
    Color? iconColor,
    Color? titleColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (iconColor ?? Colors.blue.shade600)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: iconColor ?? Colors.blue.shade600,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: titleColor ?? EduaviColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required String title,
    required String value,
    required IconData icon,
    VoidCallback? onTap,
    Color? iconColor,
    String? actionText,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? Colors.grey.shade600,
        size: 20,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: EduaviColors.textPrimary,
        ),
      ),
      subtitle: Text(
        value,
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey.shade800,
        ),
      ),
      trailing: onTap != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (actionText != null) ...[
                  Text(
                    actionText,
                    style: TextStyle(
                      color: Colors.blue.shade600,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.grey.shade400,
                ),
              ],
            )
          : null,
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: EduaviColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey.shade600,
        ),
      ),
      value: value,
      onChanged: onChanged,
      activeThumbColor: Colors.blue.shade600,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildActionTile({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    String? subtitle,
    Color? iconColor,
    Color? titleColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? Colors.grey.shade600,
        size: 20,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: titleColor ?? EduaviColors.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            )
          : null,
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: Colors.grey.shade400,
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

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

  // Métodos de acción
  Future<void> _updateNotificationSetting(String key, bool value) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({key: value});

        setState(() {
          if (key == 'notificationsEnabled') {
            _notificationsEnabled = value;
          } else if (key == 'emailNotifications') {
            _emailNotifications = value;
          }
        });
      }
    } catch (e) {
      _showErrorSnackBar('Error al actualizar configuración');
    }
  }

  void _showEditDialog(String field, String title, String currentValue) {
    final controller = TextEditingController(text: currentValue);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Editar $title'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: title,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateUserInfo(field, controller.text);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateUserInfo(String field, String value) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && field == 'name') {
        await user.updateDisplayName(value);
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({'displayName': value});
      }

      _showSuccessSnackBar('Información actualizada');
    } catch (e) {
      _showErrorSnackBar('Error al actualizar información');
    }
  }

  Future<void> _resendVerificationEmail() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      await user?.sendEmailVerification();
      _showSuccessSnackBar('Email de verificación enviado');
    } catch (e) {
      _showErrorSnackBar('Error al enviar email de verificación');
    }
  }

  void _changePassword() {
    _showFeatureInDevelopment('Cambiar contraseña');
  }

  void _manageProfessionalProfile() {
    Navigator.pushNamed(context, '/professional-profile');
  }

  void _showPrivacyInfo() {
    _showFeatureInDevelopment('Privacidad y datos');
  }

  void _openHelpCenter() {
    _showFeatureInDevelopment('Centro de ayuda');
  }

  void _contactSupport() {
    _showFeatureInDevelopment('Contactar soporte');
  }

  void _showTermsAndConditions() {
    _showFeatureInDevelopment('Términos y condiciones');
  }

  void _showAboutApp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Acerca de Eduavi'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Eduavi v1.0.0'),
            SizedBox(height: 8),
            Text(
                'Plataforma integral para el apoyo educativo y terapéutico de niños con necesidades especiales.'),
            SizedBox(height: 16),
            Text('© 2025 Eduavi. Todos los derechos reservados.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          '⚠️ Eliminar Cuenta',
          style: TextStyle(color: Colors.red),
        ),
        content: const Text(
          'Esta acción eliminará permanentemente tu cuenta y todos tus datos. Esta acción no se puede deshacer.\n\n¿Estás seguro de que quieres continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showFeatureInDevelopment('Eliminar cuenta');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child:
                const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showFeatureInDevelopment(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature - Funcionalidad en desarrollo'),
        backgroundColor: Colors.blue.shade600,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.shade600,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
      ),
    );
  }
}

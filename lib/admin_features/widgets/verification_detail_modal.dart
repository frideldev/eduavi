import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/professional_verification.dart';
import '../../core/models/professional_profile.dart';
import '../../core/services/professional_verification_service.dart';
import 'verification_status_chip.dart';

class VerificationDetailModal extends StatefulWidget {
  final ProfessionalVerification verification;
  final ProfessionalProfile? profile;
  final VoidCallback onStatusUpdated;

  const VerificationDetailModal({
    super.key,
    required this.verification,
    required this.profile,
    required this.onStatusUpdated,
  });

  @override
  State<VerificationDetailModal> createState() =>
      _VerificationDetailModalState();
}

class _VerificationDetailModalState extends State<VerificationDetailModal> {
  late VerificationStatus _selectedStatus;
  final TextEditingController _notesController = TextEditingController();
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.verification.status;
    _notesController.text = widget.verification.reviewNotes ?? '';
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxWidth: 800,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          children: [
            // Header
            _buildHeader(),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Información del profesional
                    _buildProfessionalInfo(),
                    const SizedBox(height: 24),
                    // Información de verificación
                    _buildVerificationInfo(),
                    const SizedBox(height: 24),
                    // Documentos (si existen)
                    _buildDocumentsSection(),
                    const SizedBox(height: 24),
                    // Cambiar estado
                    _buildStatusUpdateSection(),
                  ],
                ),
              ),
            ),
            // Footer con acciones
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user,
            size: 32,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verificación Profesional',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'ID: ${widget.verification.id}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
          ),
          VerificationStatusChip(status: widget.verification.status),
          const SizedBox(width: 16),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalInfo() {
    final profile = widget.profile;

    if (profile == null) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.error, color: Colors.red.shade600),
              const SizedBox(width: 12),
              const Text('No se pudo cargar la información del profesional'),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 0,
      color: Colors.grey.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información del Profesional',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 40,
                  backgroundColor:
                      Theme.of(context).primaryColor.withOpacity(0.1),
                  backgroundImage: profile.hasProfileImage
                      ? NetworkImage(profile.profileImageUrl!)
                      : null,
                  child: !profile.hasProfileImage
                      ? Text(
                          profile.fullName.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            fontSize: 24,
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 20),
                // Información básica
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.fullName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.profession,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Theme.of(context).primaryColor,
                                ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile.specialization,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Información de contacto
            _buildInfoGrid([
              {'label': 'Email', 'value': profile.email, 'icon': Icons.email},
              {
                'label': 'Teléfono',
                'value': profile.phone,
                'icon': Icons.phone
              },
              {
                'label': 'Ubicación',
                'value': '${profile.city}, ${profile.state}',
                'icon': Icons.location_on
              },
              {
                'label': 'Experiencia',
                'value': profile.experienceText,
                'icon': Icons.work
              },
              {
                'label': 'Licencia',
                'value': profile.licenseNumber,
                'icon': Icons.badge
              },
              {
                'label': 'Institución',
                'value': profile.clinicOrInstitution,
                'icon': Icons.business
              },
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoGrid(List<Map<String, dynamic>> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Row(
          children: [
            Icon(
              item['icon'] as IconData,
              size: 16,
              color: Colors.grey[600],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item['label'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                          fontSize: 11,
                        ),
                  ),
                  Text(
                    item['value'] as String,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVerificationInfo() {
    return Card(
      elevation: 0,
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información de Verificación',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildVerificationDetail(
                    'Fecha de Solicitud',
                    _formatDateTime(widget.verification.createdAt),
                    Icons.calendar_today,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _buildVerificationDetail(
                    'Tiempo Transcurrido',
                    _formatDuration(widget.verification.timeSinceCreated),
                    Icons.access_time,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.verification.reviewedAt != null) ...[
              Row(
                children: [
                  Expanded(
                    child: _buildVerificationDetail(
                      'Última Revisión',
                      _formatDateTime(widget.verification.reviewedAt!),
                      Icons.rate_review,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _buildVerificationDetail(
                      'Revisado por',
                      widget.verification.reviewerName ?? 'Sin especificar',
                      Icons.person,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            _buildVerificationDetail(
              'Intentos de Revisión',
              widget.verification.reviewAttempts.toString(),
              Icons.refresh,
            ),
            if (widget.verification.reviewNotes?.isNotEmpty == true) ...[
              const SizedBox(height: 16),
              Text(
                'Notas de Revisión:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Text(
                  widget.verification.reviewNotes!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationDetail(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentsSection() {
    return Card(
      elevation: 0,
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.folder_outlined,
                  color: Colors.orange.shade700,
                ),
                const SizedBox(width: 12),
                Text(
                  'Documentos Subidos',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.verification.documentsUploaded.isEmpty)
              Text(
                'No se han subido documentos aún',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
              )
            else
              Column(
                children: widget.verification.documentsUploaded.map((doc) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.description,
                          color: Colors.orange.shade600,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            doc,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _viewDocument(doc),
                          icon: const Icon(Icons.visibility),
                          iconSize: 20,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusUpdateSection() {
    return Card(
      elevation: 0,
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Actualizar Estado de Verificación',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            VerificationStatusDropdown(
              currentStatus: _selectedStatus,
              onStatusChanged: (status) {
                setState(() {
                  _selectedStatus = status;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notas de Revisión',
                hintText: 'Agregue comentarios sobre la verificación...',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          // Botón de eliminar (solo si es necesario)
          if (widget.verification.status == VerificationStatus.pending)
            TextButton.icon(
              onPressed: _isUpdating ? null : _deleteVerification,
              icon: const Icon(Icons.delete, color: Colors.red),
              label: const Text(
                'Eliminar',
                style: TextStyle(color: Colors.red),
              ),
            ),
          const Spacer(),
          // Botón cancelar
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          const SizedBox(width: 16),
          // Botón actualizar
          ElevatedButton.icon(
            onPressed: _isUpdating ? null : _updateVerification,
            icon: _isUpdating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(_isUpdating ? 'Actualizando...' : 'Actualizar Estado'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays} días';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} horas';
    } else {
      return '${duration.inMinutes} minutos';
    }
  }

  void _viewDocument(String documentUrl) {
    // En una implementación real, esto abriría el documento
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Abriendo documento: $documentUrl'),
        action: SnackBarAction(
          label: 'Copiar URL',
          onPressed: () {
            Clipboard.setData(ClipboardData(text: documentUrl));
          },
        ),
      ),
    );
  }

  Future<void> _updateVerification() async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    try {
      await ProfessionalVerificationService.updateVerificationStatus(
        widget.verification
            .id, // Ahora es solo el ID del perfil como primer parámetro
        _selectedStatus,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Estado actualizado a: ${_selectedStatus.displayName}',
            ),
            backgroundColor: Colors.green,
          ),
        );

        widget.onStatusUpdated();
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _deleteVerification() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: const Text(
          '¿Está seguro de que desea eliminar esta verificación? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ProfessionalVerificationService.deleteVerification(
          widget.verification.id,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Verificación eliminada exitosamente'),
              backgroundColor: Colors.orange,
            ),
          );

          widget.onStatusUpdated();
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al eliminar: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

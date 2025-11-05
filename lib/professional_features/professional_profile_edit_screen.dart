import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/models/professional_profile.dart';
import '../../core/services/professional_profile_service.dart';
import '../../core/theme/colors.dart';

class ProfessionalProfileEditScreen extends StatefulWidget {
  final ProfessionalProfile? profile;

  const ProfessionalProfileEditScreen({
    super.key,
    this.profile,
  });

  @override
  State<ProfessionalProfileEditScreen> createState() =>
      _ProfessionalProfileEditScreenState();
}

class _ProfessionalProfileEditScreenState
    extends State<ProfessionalProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final ProfessionalProfileService _profileService =
      ProfessionalProfileService();

  bool _isLoading = false;
  bool get _isEditing => widget.profile != null;

  // Controllers para los campos del formulario
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _professionController;
  late TextEditingController _specializationController;
  late TextEditingController _descriptionController;
  late TextEditingController _educationController;
  late TextEditingController _licenseNumberController;
  late TextEditingController _clinicOrInstitutionController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _yearsOfExperienceController;

  // Listas editables
  List<String> _certifications = [];
  List<String> _languages = [];
  List<String> _servicesOffered = [];
  Map<String, double> _pricing = {};

  // Controllers para agregar nuevos elementos
  final TextEditingController _newCertificationController =
      TextEditingController();
  final TextEditingController _newLanguageController = TextEditingController();
  final TextEditingController _newServiceController = TextEditingController();
  final TextEditingController _newPriceServiceController =
      TextEditingController();
  final TextEditingController _newPriceAmountController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final profile = widget.profile;
    final user = FirebaseAuth.instance.currentUser;

    _firstNameController =
        TextEditingController(text: profile?.firstName ?? '');
    _lastNameController = TextEditingController(text: profile?.lastName ?? '');
    _emailController =
        TextEditingController(text: profile?.email ?? user?.email ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
    _professionController =
        TextEditingController(text: profile?.profession ?? '');
    _specializationController =
        TextEditingController(text: profile?.specialization ?? '');
    _descriptionController =
        TextEditingController(text: profile?.description ?? '');
    _educationController =
        TextEditingController(text: profile?.education ?? '');
    _licenseNumberController =
        TextEditingController(text: profile?.licenseNumber ?? '');
    _clinicOrInstitutionController =
        TextEditingController(text: profile?.clinicOrInstitution ?? '');
    _addressController = TextEditingController(text: profile?.address ?? '');
    _cityController = TextEditingController(text: profile?.city ?? '');
    _stateController = TextEditingController(text: profile?.state ?? '');
    _yearsOfExperienceController = TextEditingController(
      text: profile?.yearsOfExperience.toString() ?? '0',
    );

    // Inicializar listas
    _certifications = List.from(profile?.certifications ?? []);
    _languages = List.from(profile?.languages ?? []);
    _servicesOffered = List.from(profile?.servicesOffered ?? []);
    _pricing = Map<String, double>.from(
      profile?.pricing.map((key, value) => MapEntry(key, value.toDouble())) ??
          {},
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _professionController.dispose();
    _specializationController.dispose();
    _descriptionController.dispose();
    _educationController.dispose();
    _licenseNumberController.dispose();
    _clinicOrInstitutionController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _yearsOfExperienceController.dispose();
    _newCertificationController.dispose();
    _newLanguageController.dispose();
    _newServiceController.dispose();
    _newPriceServiceController.dispose();
    _newPriceAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Perfil' : 'Crear Perfil Profesional'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Guardar'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPersonalInfoSection(),
              const SizedBox(height: 24),
              _buildProfessionalInfoSection(),
              const SizedBox(height: 24),
              _buildCertificationsSection(),
              const SizedBox(height: 24),
              _buildLanguagesSection(),
              const SizedBox(height: 24),
              _buildServicesSection(),
              const SizedBox(height: 24),
              _buildPricingSection(),
              const SizedBox(height: 24),
              _buildLocationSection(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalInfoSection() {
    return _buildSection(
      title: 'Información Personal',
      icon: Icons.person_outline,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty == true ? 'Campo requerido' : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(
                  labelText: 'Apellido *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty == true ? 'Campo requerido' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            labelText: 'Email *',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value?.isEmpty == true) return 'Campo requerido';
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
              return 'Email inválido';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _phoneController,
          decoration: const InputDecoration(
            labelText: 'Teléfono *',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.phone,
          validator: (value) =>
              value?.isEmpty == true ? 'Campo requerido' : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Descripción profesional',
            border: OutlineInputBorder(),
            hintText:
                'Describe brevemente tu experiencia y enfoque profesional...',
          ),
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildProfessionalInfoSection() {
    return _buildSection(
      title: 'Información Profesional',
      icon: Icons.work_outline,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _professionController.text.isNotEmpty
              ? _professionController.text
              : null,
          decoration: const InputDecoration(
            labelText: 'Profesión *',
            border: OutlineInputBorder(),
          ),
          items: ProfessionType.values.map((profession) {
            return DropdownMenuItem(
              value: profession.displayName,
              child: Text(profession.displayName),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _professionController.text = value ?? '';
            });
          },
          validator: (value) => value == null ? 'Campo requerido' : null,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _specializationController.text.isNotEmpty
              ? _specializationController.text
              : null,
          decoration: const InputDecoration(
            labelText: 'Especialización *',
            border: OutlineInputBorder(),
          ),
          items: SpecializationType.values.map((specialization) {
            return DropdownMenuItem(
              value: specialization.displayName,
              child: Text(specialization.displayName),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _specializationController.text = value ?? '';
            });
          },
          validator: (value) => value == null ? 'Campo requerido' : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _yearsOfExperienceController,
          decoration: const InputDecoration(
            labelText: 'Años de experiencia *',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value?.isEmpty == true) return 'Campo requerido';
            if (int.tryParse(value!) == null) return 'Debe ser un número';
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _licenseNumberController,
          decoration: const InputDecoration(
            labelText: 'Número de licencia profesional *',
            border: OutlineInputBorder(),
          ),
          validator: (value) =>
              value?.isEmpty == true ? 'Campo requerido' : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _clinicOrInstitutionController,
          decoration: const InputDecoration(
            labelText: 'Clínica o institución *',
            border: OutlineInputBorder(),
          ),
          validator: (value) =>
              value?.isEmpty == true ? 'Campo requerido' : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _educationController,
          decoration: const InputDecoration(
            labelText: 'Educación *',
            border: OutlineInputBorder(),
            hintText: 'Ej: Licenciatura en Psicología - Universidad XYZ',
          ),
          maxLines: 3,
          validator: (value) =>
              value?.isEmpty == true ? 'Campo requerido' : null,
        ),
      ],
    );
  }

  Widget _buildCertificationsSection() {
    return _buildSection(
      title: 'Certificaciones',
      icon: Icons.card_membership_outlined,
      children: [
        ...(_certifications
            .map((cert) => _buildListItem(
                  cert,
                  onDelete: () => setState(() => _certifications.remove(cert)),
                ))
            .toList()),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _newCertificationController,
                decoration: const InputDecoration(
                  labelText: 'Nueva certificación',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _addCertification,
              icon: const Icon(Icons.add),
              style: IconButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLanguagesSection() {
    return _buildSection(
      title: 'Idiomas',
      icon: Icons.language_outlined,
      children: [
        ...(_languages
            .map((lang) => _buildListItem(
                  lang,
                  onDelete: () => setState(() => _languages.remove(lang)),
                ))
            .toList()),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _newLanguageController,
                decoration: const InputDecoration(
                  labelText: 'Nuevo idioma',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _addLanguage,
              icon: const Icon(Icons.add),
              style: IconButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildServicesSection() {
    return _buildSection(
      title: 'Servicios Ofrecidos',
      icon: Icons.medical_services_outlined,
      children: [
        ...(_servicesOffered
            .map((service) => _buildListItem(
                  service,
                  onDelete: () =>
                      setState(() => _servicesOffered.remove(service)),
                ))
            .toList()),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _newServiceController,
                decoration: const InputDecoration(
                  labelText: 'Nuevo servicio',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _addService,
              icon: const Icon(Icons.add),
              style: IconButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPricingSection() {
    return _buildSection(
      title: 'Precios de Consulta',
      icon: Icons.attach_money_outlined,
      children: [
        ...(_pricing.entries
            .map((entry) => _buildPriceItem(
                  entry.key,
                  entry.value,
                  onDelete: () => setState(() => _pricing.remove(entry.key)),
                ))
            .toList()),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _newPriceServiceController,
                decoration: const InputDecoration(
                  labelText: 'Tipo de consulta',
                  border: OutlineInputBorder(),
                  hintText: 'Ej: Consulta inicial',
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: _newPriceAmountController,
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  border: OutlineInputBorder(),
                  prefixText: '\$',
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _addPrice,
              icon: const Icon(Icons.add),
              style: IconButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationSection() {
    return _buildSection(
      title: 'Ubicación',
      icon: Icons.location_on_outlined,
      children: [
        TextFormField(
          controller: _addressController,
          decoration: const InputDecoration(
            labelText: 'Dirección *',
            border: OutlineInputBorder(),
          ),
          validator: (value) =>
              value?.isEmpty == true ? 'Campo requerido' : null,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'Ciudad *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty == true ? 'Campo requerido' : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _stateController,
                decoration: const InputDecoration(
                  labelText: 'Estado *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty == true ? 'Campo requerido' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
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
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: Colors.blue.shade600,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: EduaviColors.textPrimary,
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

  Widget _buildListItem(String item, {required VoidCallback onDelete}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              item,
              style: const TextStyle(
                fontSize: 14,
                color: EduaviColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            iconSize: 20,
            color: Colors.red.shade400,
            constraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceItem(String service, double price,
      {required VoidCallback onDelete}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              service,
              style: const TextStyle(
                fontSize: 14,
                color: EduaviColors.textPrimary,
              ),
            ),
          ),
          Text(
            '\$${price.toStringAsFixed(0)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade600,
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            iconSize: 20,
            color: Colors.red.shade400,
            constraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  void _addCertification() {
    final text = _newCertificationController.text.trim();
    if (text.isNotEmpty && !_certifications.contains(text)) {
      setState(() {
        _certifications.add(text);
        _newCertificationController.clear();
      });
    }
  }

  void _addLanguage() {
    final text = _newLanguageController.text.trim();
    if (text.isNotEmpty && !_languages.contains(text)) {
      setState(() {
        _languages.add(text);
        _newLanguageController.clear();
      });
    }
  }

  void _addService() {
    final text = _newServiceController.text.trim();
    if (text.isNotEmpty && !_servicesOffered.contains(text)) {
      setState(() {
        _servicesOffered.add(text);
        _newServiceController.clear();
      });
    }
  }

  void _addPrice() {
    final service = _newPriceServiceController.text.trim();
    final priceText = _newPriceAmountController.text.trim();
    final price = double.tryParse(priceText);

    if (service.isNotEmpty && price != null && price > 0) {
      setState(() {
        _pricing[service] = price;
        _newPriceServiceController.clear();
        _newPriceAmountController.clear();
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      final profile = ProfessionalProfile(
        id: widget.profile?.id ?? '',
        userId: user.uid,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        profession: _professionController.text.trim(),
        specialization: _specializationController.text.trim(),
        description: _descriptionController.text.trim(),
        education: _educationController.text.trim(),
        certifications: _certifications,
        languages: _languages,
        yearsOfExperience: int.parse(_yearsOfExperienceController.text),
        licenseNumber: _licenseNumberController.text.trim(),
        clinicOrInstitution: _clinicOrInstitutionController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        servicesOffered: _servicesOffered,
        availability: {}, // Se puede implementar más tarde
        rating: widget.profile?.rating ?? 0.0,
        totalReviews: widget.profile?.totalReviews ?? 0,
        reviews: widget.profile?.reviews ?? [],
        pricing: _pricing,
        isVerified: widget.profile?.isVerified ?? false,
        isActive: widget.profile?.isActive ?? true,
        verifiedAt: widget.profile?.verifiedAt,
        createdAt: widget.profile?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        profileImageUrl: widget.profile?.profileImageUrl,
        galleryImages: widget.profile?.galleryImages ?? [],
        socialLinks: widget.profile?.socialLinks ?? {},
      );

      if (_isEditing) {
        await _profileService.updateProfessionalProfile(
          widget.profile!.id,
          profile.toFirestore(),
        );
      } else {
        await _profileService.createProfessionalProfile(profile);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing
                ? 'Perfil actualizado exitosamente'
                : 'Perfil creado exitosamente'),
            backgroundColor: Colors.green.shade600,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

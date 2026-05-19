import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/provider/comProf_provider.dart';
import 'package:project/routes/app_routes.dart';

class CompanyRegistrationScreen extends ConsumerStatefulWidget {
  final String userId;
  final Function(bool)? onProfileCreated;

  const CompanyRegistrationScreen({
    super.key,
    required this.userId,
    this.onProfileCreated,
  });

  @override
  ConsumerState<CompanyRegistrationScreen> createState() =>
      _CompanyRegistrationScreenState();
}

class _CompanyRegistrationScreenState
    extends ConsumerState<CompanyRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _industryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _websiteController = TextEditingController();
  final _locationController = TextEditingController();
  // final _specialtyController = TextEditingController();
  // final List<String> _specialties = [];
  bool _isSubmitting = false;
  String? _organizationType = 'Privately held';
  String? _size = '2-10 employees';

  @override
  void initState() {
    super.initState();
    final authState = ref.read(authProvider);
    if (!authState.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _industryController.dispose();
    _descriptionController.dispose();
    _websiteController.dispose();
    _locationController.dispose();
    // _specialtyController.dispose();
    super.dispose();
  }

  // void _addSpecialty() {
  //   final specialty = _specialtyController.text.trim();
  //   if (specialty.isNotEmpty && !_specialties.contains(specialty)) {
  //     setState(() {
  //       _specialties.add(specialty);
  //       _specialtyController.clear();
  //     });
  //   }
  // }

  // void _removeSpecialty(String specialty) {
  //   setState(() {
  //     _specialties.remove(specialty);
  //   });
  // }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && !_isSubmitting) {
      setState(() {
        _isSubmitting = true;
      });

      try {
        final authState = ref.read(authProvider);
        if (!authState.isAuthenticated) {
          throw Exception('User not authenticated. Please log in again.');
        }
        final token = await userSessionService.token;
        if (token == null || token.isEmpty) {
          throw Exception(
            'Authentication token not found. Please log in again.',
          );
        }

        await ref
            .read(comProfileProvider.notifier)
            .createComProfile(
              userId: widget.userId,
              name: _nameController.text.trim(),
              industry:
                  _industryController.text.trim().isEmpty
                      ? null
                      : _industryController.text.trim(),
              description:
                  _descriptionController.text.trim().isEmpty
                      ? null
                      : _descriptionController.text.trim(),
              website:
                  _websiteController.text.trim().isEmpty
                      ? null
                      : _websiteController.text.trim(),
              // specialties: _specialties.isEmpty ? null : _specialties,
              organizationType: _organizationType,
              size: _size,
              location:
                  _locationController.text.trim().isEmpty
                      ? null
                      : _locationController.text.trim(),
              token: token,
            );

        if (!mounted) return;

        widget.onProfileCreated?.call(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Company profile created successfully')),
        );

        Navigator.pop(context, true);
      } catch (e) {
        if (!mounted) return;

        String errorMessage = 'Failed to create profile: $e';
        if (e.toString().contains('401') ||
            e.toString().toLowerCase().contains('expired')) {
          errorMessage = 'Session expired. Please log in again.';
          ref.read(authProvider.notifier).logout();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacementNamed(context, AppRoutes.login);
          });
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
        widget.onProfileCreated?.call(false);
        Navigator.pop(context, false);
      } finally {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F2EF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Create Company Profile',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF0A66C2)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Company Details'),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _nameController,
                label: 'Company Name *',
                hint: 'e.g., TechCorp Inc.',
                validator:
                    (value) =>
                        value?.isEmpty ?? true
                            ? 'Company name is required'
                            : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _industryController,
                label: 'Industry',
                hint: 'e.g., Software Development',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Describe your company...',
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _locationController,
                label: 'Location',
                hint: 'e.g., San Francisco, CA',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _websiteController,
                label: 'Website',
                hint: 'e.g., https://www.example.com',
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final urlPattern = RegExp(
                      r'^(https?:\/\/)?[\w\-]+(\.[\w\-]+)+[/#?]?.*$',
                    );
                    return urlPattern.hasMatch(value)
                        ? null
                        : 'Enter a valid URL';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildOrganizationTypeDropdown(),
              const SizedBox(height: 16),
              _buildsizeDropdown(),
              const SizedBox(height: 24),
              _buildSectionTitle('Specialties'),
              // const SizedBox(height: 8),
              // _buildSpecialtyInput(),
              // const SizedBox(height: 8),
              // _buildSpecialtyChips(),
              const SizedBox(height: 32),
              Center(
                child:
                    _isSubmitting
                        ? const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF0A66C2),
                          ),
                        )
                        : ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0A66C2),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            elevation: 2,
                          ),
                          child: const Text(
                            'Create Profile',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.black54),
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF0A66C2), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      validator: validator,
    );
  }

  // Widget _buildSpecialtyInput() {
  //   return Row(
  //     children: [
  //       Expanded(
  //         child: TextFormField(
  //           controller: _specialtyController,
  //           decoration: InputDecoration(
  //             labelText: 'Add Specialty',
  //             hintText: 'e.g., Artificial Intelligence',
  //             labelStyle: const TextStyle(color: Colors.black54),
  //             hintStyle: const TextStyle(color: Colors.grey),
  //             filled: true,
  //             fillColor: Colors.white,
  //             border: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(8),
  //               borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
  //             ),
  //             enabledBorder: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(8),
  //               borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
  //             ),
  //             focusedBorder: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(8),
  //               borderSide: const BorderSide(color: Color(0xFF0A66C2), width: 2),
  //             ),
  //             contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  //           ),
  //           onFieldSubmitted: (_) => _addSpecialty(),
  //         ),
  //       ),
  //       const SizedBox(width: 8),
  //       IconButton(
  //         onPressed: _addSpecialty,
  //         icon: const Icon(Icons.add_circle, color: Color(0xFF0A66C2)),
  //         tooltip: 'Add Specialty',
  //       ),
  //     ],
  //   );
  // }

  // Widget _buildSpecialtyChips() {
  //   return Wrap(
  //     spacing: 8,
  //     runSpacing: 8,
  //     children: _specialties.map((specialty) {
  //       return Chip(
  //         label: Text(
  //           specialty,
  //           style: const TextStyle(color: Colors.black87),
  //         ),
  //         backgroundColor: Colors.white,
  //         deleteIcon: const Icon(Icons.close, size: 18, color: Colors.black54),
  //         onDeleted: () => _removeSpecialty(specialty),
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(16),
  //           side: const BorderSide(color: Color(0xFFE5E5E5)),
  //         ),
  //         padding: const EdgeInsets.symmetric(horizontal: 8),
  //       );
  //     }).toList(),
  //   );
  // }

  Widget _buildOrganizationTypeDropdown() {
    return DropdownButtonFormField<String>(
      value: _organizationType,
      decoration: InputDecoration(
        labelText: 'Organization Type *',
        labelStyle: const TextStyle(color: Colors.black54),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF0A66C2), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      items: const [
        DropdownMenuItem(
          value: 'Public company',
          child: Text('Public company'),
        ),
        DropdownMenuItem(value: 'Self employed', child: Text('Self employed')),
        DropdownMenuItem(
          value: 'Government agency',
          child: Text('Government agency'),
        ),
        DropdownMenuItem(value: 'Nonprofit', child: Text('Nonprofit')),
        DropdownMenuItem(
          value: 'Sole proprietorship',
          child: Text('Sole proprietorship'),
        ),
        DropdownMenuItem(
          value: 'Privately held',
          child: Text('Privately held'),
        ),
        DropdownMenuItem(value: 'Partnership', child: Text('Partnership')),
      ],
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _organizationType = value;
          });
        }
      },
      validator:
          (value) =>
              value == null ? 'Please select an organization type' : null,
    );
  }

  Widget _buildsizeDropdown() {
    return DropdownButtonFormField<String>(
      value: _size,
      decoration: InputDecoration(
        labelText: 'Company Size *',
        labelStyle: const TextStyle(color: Colors.black54),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF0A66C2), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      items: const [
        DropdownMenuItem(value: '0-1 employees', child: Text('0-1 employees')),
        DropdownMenuItem(
          value: '2-10 employees',
          child: Text('2-10 employees'),
        ),
        DropdownMenuItem(
          value: '11-50 employees',
          child: Text('11-50 employees'),
        ),
        DropdownMenuItem(
          value: '51-200 employees',
          child: Text('51-200 employees'),
        ),
        DropdownMenuItem(
          value: '201-500 employees',
          child: Text('201-500 employees'),
        ),
        DropdownMenuItem(
          value: '501-1000 employees',
          child: Text('501-1000 employees'),
        ),
        DropdownMenuItem(
          value: '1001-5000 employees',
          child: Text('1001-5000 employees'),
        ),
        DropdownMenuItem(
          value: '5001-10000 employees',
          child: Text('5001-10000 employees'),
        ),
        DropdownMenuItem(
          value: '10000+ employees',
          child: Text('10000+ employees'),
        ),
      ],
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _size = value;
          });
        }
      },
      validator:
          (value) => value == null ? 'Please select a company size' : null,
    );
  }
}

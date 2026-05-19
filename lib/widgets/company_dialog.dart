import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/provider/comProf_provider.dart';
import 'package:project/routes/app_routes.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:developer' as dev;
import 'package:project/features/auth/domain/auth_provider.dart';

class CreateCompanyDialog extends ConsumerStatefulWidget {
  final String adminEmail;

  const CreateCompanyDialog({super.key, required this.adminEmail});

  @override
  ConsumerState<CreateCompanyDialog> createState() =>
      _CreateCompanyDialogState();
}

class _CreateCompanyDialogState extends ConsumerState<CreateCompanyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _industryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _aboutController = TextEditingController();
  final _websiteController = TextEditingController();
  final _locationController = TextEditingController();
  // final _specialtyController = TextEditingController();
  final List<String> _specialties = [];
  String? _logoFilePath;
  String? _logoFileName;
  String? _organizationType = 'Privately held';
  String? _size = '2-10 employees';
  bool _isSubmitting = false;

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
    _companyNameController.dispose();
    _industryController.dispose();
    _descriptionController.dispose();
    _aboutController.dispose();
    _websiteController.dispose();
    _locationController.dispose();
    // _specialtyController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _logoFilePath = result.files.single.path;
          _logoFileName = result.files.single.name;
        });
        dev.log("✅ Logo selected: $_logoFileName", name: "CreateCompanyDialog");
      }
    } catch (e) {
      dev.log("❌ Error picking logo: $e", name: "CreateCompanyDialog");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking logo: ${e.toString()}')),
        );
      }
    }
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

  Future<void> _submit() async {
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

        final userId = widget.adminEmail;

        await ref
            .read(comProfileProvider.notifier)
            .createComProfile(
              userId: userId,
              name: _companyNameController.text.trim(),
              industry:
                  _industryController.text.trim().isEmpty
                      ? null
                      : _industryController.text.trim(),
              description:
                  _descriptionController.text.trim().isEmpty
                      ? null
                      : _descriptionController.text.trim(),
              about:
                  _aboutController.text.trim().isEmpty
                      ? null
                      : _aboutController.text.trim(),
              website:
                  _websiteController.text.trim().isEmpty
                      ? null
                      : _websiteController.text.trim(),
              location:
                  _locationController.text.trim().isEmpty
                      ? null
                      : _locationController.text.trim(),
              // specialties: _specialties.isEmpty ? null : _specialties,
              organizationType: _organizationType,
              size: _size,
              logoFilePath: _logoFilePath,
              token: token,
            );

        if (mounted) {
          Navigator.pushNamed(
            context,
            AppRoutes.companyProfile,
            arguments: {'userId': userId, 'isNew': true, 'token': token},
          );
        }
      } catch (e) {
        dev.log(
          "❌ Error creating company profile: $e",
          name: "CreateCompanyDialog",
        );
        if (mounted) {
          String errorMessage = 'Error creating profile: ${e.toString()}';
          if (e.toString().contains('401') ||
              e.toString().toLowerCase().contains('expired')) {
            errorMessage = 'Session expired. Please log in again.';
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            });
          }
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(errorMessage)));
        }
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
    return AlertDialog(
      backgroundColor: const Color(0xFFF3F2EF),
      title: const Text(
        'Create Company Profile',
        style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                controller: _companyNameController,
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
                controller: _aboutController,
                label: 'About',
                hint: 'What does your company do?',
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
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _logoFileName ?? 'No logo selected',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _pickLogo,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A66C2),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Upload Logo'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // const Text(
              //   'Specialties',
              //   style: TextStyle(
              //     fontSize: 16,
              //     fontWeight: FontWeight.w600,
              //     color: Colors.black87,
              //   ),
              // ),
              // // const SizedBox(height: 8),
              // // _buildSpecialtyInput(),
              // const SizedBox(height: 8),
              // _buildSpecialtyChips(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Color(0xFF0A66C2)),
          ),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0A66C2),
            foregroundColor: Colors.white,
          ),
          child:
              _isSubmitting
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                  : const Text('Create'),
        ),
      ],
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
      enabled: !_isSubmitting,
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
  //           enabled: !_isSubmitting,
  //         ),
  //       ),
  //       const SizedBox(width: 8),
  //       IconButton(
  //         onPressed: _isSubmitting ? null : _addSpecialty,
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
  //         onDeleted: _isSubmitting ? null : () => _removeSpecialty(specialty),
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
      onChanged:
          _isSubmitting
              ? null
              : (value) {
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
      onChanged:
          _isSubmitting
              ? null
              : (value) {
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

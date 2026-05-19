import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/provider/comProf_provider.dart';

class EditComDialog extends ConsumerStatefulWidget {
  final ComProfileState cprofile;
  final String token;

  const EditComDialog({Key? key, required this.cprofile, required this.token})
    : super(key: key);

  @override
  _EditComDialogState createState() => _EditComDialogState();
}

class _EditComDialogState extends ConsumerState<EditComDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _companyNameController;
  late TextEditingController _descriptionController;
  late TextEditingController _aboutController;
  late TextEditingController _websiteController;
  late TextEditingController _locationController;
  late TextEditingController _industryController;
  // late TextEditingController _specialtyController;
  // late List<String> _specialties;
  late String? _organizationType;
  late String? _size;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _companyNameController = TextEditingController(
      text: widget.cprofile.companyName,
    );
    _descriptionController = TextEditingController(
      text: widget.cprofile.description,
    );
    _aboutController = TextEditingController(text: widget.cprofile.about);
    _websiteController = TextEditingController(text: widget.cprofile.website);
    _locationController = TextEditingController(text: widget.cprofile.location);
    _industryController = TextEditingController(text: widget.cprofile.industry);
    // _specialtyController = TextEditingController();
    // _specialties = List.from(widget.cprofile.specialties);
    _organizationType = widget.cprofile.organizationType;
    _size = widget.cprofile.size;
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _descriptionController.dispose();
    _aboutController.dispose();
    _websiteController.dispose();
    _locationController.dispose();
    _industryController.dispose();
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

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate() && !_isLoading) {
      setState(() {
        _isLoading = true;
      });

      try {
        await ref
            .read(comProfileProvider.notifier)
            .updateComProfile(
              name: _companyNameController.text.trim(),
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
              industry:
                  _industryController.text.trim().isEmpty
                      ? null
                      : _industryController.text.trim(),
              // specialties: _specialties.isEmpty ? null : _specialties,
              organizationType: _organizationType,
              size: _size,
              token: widget.token,
            );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Company profile updated successfully'),
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update profile: $e')),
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

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFFF3F2EF),
      title: const Text(
        'Edit Company Profile',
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
              _buildCompanySizeDropdown(),
              const SizedBox(height: 16),
              // const Text(
              //   'Specialties',
              //   style: TextStyle(
              //     fontSize: 16,
              //     fontWeight: FontWeight.w600,
              //     color: Colors.black87,
              //   ),
              // ),
              // const SizedBox(height: 8),
              // _buildSpecialtyInput(),
              // const SizedBox(height: 8),
              // _buildSpecialtyChips(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Color(0xFF0A66C2)),
          ),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveProfile,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0A66C2),
            foregroundColor: Colors.white,
          ),
          child:
              _isLoading
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                  : const Text('Save'),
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
      enabled: !_isLoading,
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
  //           enabled: !_isLoading,
  //         ),
  //       ),
  //       const SizedBox(width: 8),
  //       IconButton(
  //         onPressed: _isLoading ? null : _addSpecialty,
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
  //         onDeleted: _isLoading ? null : () => _removeSpecialty(specialty),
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
          _isLoading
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

  Widget _buildCompanySizeDropdown() {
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
          _isLoading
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

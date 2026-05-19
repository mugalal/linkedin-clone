import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:project/provider/profile_provider.dart';

class ExperienceForm extends StatefulWidget {
  final Function(
    String position,
    String companyName,
    String startDate,
    String? endDate,
    String description,
    bool isCurrent,
    List<String> skills,
    String location,
  )
  onSave;
  final Map<String, dynamic>? existingExperience;

  const ExperienceForm({
    Key? key,
    required this.onSave,
    this.existingExperience,
  }) : super(key: key);

  @override
  _ExperienceFormState createState() => _ExperienceFormState();
}

class _ExperienceFormState extends State<ExperienceForm> {
  final _formKey = GlobalKey<FormState>();
  final _positionController = TextEditingController();
  final _companyController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _skillsController = TextEditingController();
  final _locationController = TextEditingController();
  bool _isCurrent = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingExperience != null) {
      _positionController.text = widget.existingExperience!['position'] ?? '';
      _companyController.text = widget.existingExperience!['companyName'] ?? '';
      _startDateController.text = widget.existingExperience!['startDate'] ?? '';
      _endDateController.text = widget.existingExperience!['endDate'] ?? '';
      _descriptionController.text =
          widget.existingExperience!['description'] ?? '';
      _locationController.text = widget.existingExperience!['location'] ?? '';
      _isCurrent = widget.existingExperience!['currentJob'] ?? false;
      _skillsController.text =
          (widget.existingExperience!['skills'] as List<dynamic>?)?.join(
            ', ',
          ) ??
          '';
    }
  }

  @override
  void dispose() {
    _positionController.dispose();
    _companyController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _descriptionController.dispose();
    _skillsController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.existingExperience == null
                ? 'Add Experience'
                : 'Edit Experience',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _positionController,
            decoration: const InputDecoration(
              labelText: 'Position',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your position';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _companyController,
            decoration: const InputDecoration(
              labelText: 'Company Name',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter company name';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: 'Location',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              hintText: 'e.g., San Francisco, CA or Remote',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter location';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _startDateController,
            decoration: const InputDecoration(
              labelText: 'Start Date',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              suffixIcon: Icon(Icons.calendar_today),
            ),
            readOnly: true,
            onTap: () => _selectDate(context, _startDateController),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please select a start date';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _endDateController,
                  decoration: const InputDecoration(
                    labelText: 'End Date',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  readOnly: true,
                  onTap:
                      _isCurrent
                          ? null
                          : () => _selectDate(context, _endDateController),
                  enabled: !_isCurrent,
                ),
              ),
              const SizedBox(width: 16),
              Checkbox(
                value: _isCurrent,
                onChanged: (value) {
                  setState(() {
                    _isCurrent = value ?? false;
                    if (_isCurrent) {
                      _endDateController.clear();
                    }
                  });
                },
              ),
              const Text('Current'),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              hintText: 'Describe your responsibilities and achievements',
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _skillsController,
            decoration: const InputDecoration(
              labelText: 'Skills (comma separated)',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              hintText: 'e.g., React, Node.js, Project Management',
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final skills =
                    _skillsController.text
                        .split(',')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList();

                widget.onSave(
                  _positionController.text,
                  _companyController.text,
                  _startDateController.text,
                  _isCurrent ? null : _endDateController.text,
                  _descriptionController.text,
                  _isCurrent,
                  skills,
                  _locationController.text,
                );
              }
            },
            child: Text(
              widget.existingExperience == null
                  ? 'Save Experience'
                  : 'Update Experience',
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// Experience Card Widget
class ExperienceCard extends StatelessWidget {
  final Map<String, dynamic> experience;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ExperienceCard({
    super.key,
    required this.experience,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              experience['position'] ?? '',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              experience['companyName'] ?? '',
              style: const TextStyle(fontSize: 14),
            ),
            if (experience['location']?.isNotEmpty ?? false)
              Text(
                experience['location'] ?? '',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            const SizedBox(height: 8),
            Text(
              '${experience['startDate']?.split('T').first ?? ''} - ${experience['currentJob'] == true ? 'Present' : experience['endDate']?.split('T').first ?? ''}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            if (experience['description']?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  experience['description'] ?? '',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            if (experience['skills'] != null &&
                (experience['skills'] as List).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 4,
                  children:
                      (experience['skills'] as List)
                          .map(
                            (skill) => Chip(
                              label: Text(skill.toString()),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          )
                          .toList(),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Helper functions to show the forms
void showAddExperienceForm(BuildContext context, ProfileNotifier notifier) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SingleChildScrollView(
          child: ExperienceForm(
            onSave: (
              position,
              companyName,
              startDate,
              endDate,
              description,
              isCurrent,
              skills,
              location,
            ) async {
              final data = {
                'position': position,
                'companyName': companyName,
                'startDate': startDate,
                'endDate': endDate,
                'description': description,
                'currentJob': isCurrent,
                'skills': skills,
                'location': location,
              };
              try {
                await notifier.addExperience(data);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Experience added successfully'),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to add experience: $e')),
                );
              }
            },
          ),
        ),
      );
    },
  );
}

void showEditExperienceForm(
  BuildContext context,
  ProfileNotifier notifier,
  Map<String, dynamic> experience,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SingleChildScrollView(
          child: ExperienceForm(
            existingExperience: experience,
            onSave: (
              position,
              companyName,
              startDate,
              endDate,
              description,
              isCurrent,
              skills,
              location,
            ) async {
              final updatedExperience = {
                'position': position,
                'companyName': companyName,
                'startDate': startDate,
                'endDate': endDate,
                'description': description,
                'currentJob': isCurrent,
                'skills': skills,
                'location': location,
              };
              try {
                await notifier.updateExperience(
                  experience['id'],
                  updatedExperience,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Experience updated successfully'),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to update experience: $e')),
                );
              }
            },
          ),
        ),
      );
    },
  );
}

// Experience Section Widget
class ExperienceSection extends ConsumerWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(profileProvider.notifier);
    final profile = ref.watch(profileProvider);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Experience',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => showAddExperienceForm(context, notifier),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (profile.workExperience?.isEmpty ?? true)
            const Text('No experience added yet')
          else
            ...profile.workExperience!.map(
              (exp) => ExperienceCard(
                experience: exp,
                onEdit: () => showEditExperienceForm(context, notifier, exp),
                onDelete: () async {
                  try {
                    await notifier.deleteExperience(exp['id']);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Experience deleted successfully'),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to delete experience: $e'),
                      ),
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:project/provider/profile_provider.dart';

class EducationForm extends StatefulWidget {
  final Function(
    String school,
    String degree,
    String startDate,
    String? endDate,
    List<String> skills,
  )
  onSave;
  final Map<String, dynamic>? existingEducation;

  const EducationForm({Key? key, required this.onSave, this.existingEducation})
    : super(key: key);

  @override
  _EducationFormState createState() => _EducationFormState();
}

class _EducationFormState extends State<EducationForm> {
  final _formKey = GlobalKey<FormState>();
  final _schoolController = TextEditingController();
  final _degreeController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _skillsController = TextEditingController();
  bool _isCurrent = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingEducation != null) {
      _schoolController.text = widget.existingEducation!['school'] ?? '';
      _degreeController.text = widget.existingEducation!['degree'] ?? '';
      _startDateController.text = widget.existingEducation!['startDate'] ?? '';
      _endDateController.text = widget.existingEducation!['endDate'] ?? '';
      _isCurrent = widget.existingEducation!['endDate'] == null;
      _skillsController.text =
          (widget.existingEducation!['skills'] as List<dynamic>?)?.join(', ') ??
          '';
    }
  }

  @override
  void dispose() {
    _schoolController.dispose();
    _degreeController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _skillsController.dispose();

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
            widget.existingEducation == null
                ? 'Add Education'
                : 'Edit Education',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _schoolController,
            decoration: const InputDecoration(
              labelText: 'School/University',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a school name';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _degreeController,
            decoration: const InputDecoration(
              labelText: 'Degree/Program',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a degree';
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
            controller: _skillsController,
            decoration: const InputDecoration(
              labelText: 'Skills (comma separated)',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              hintText: 'e.g., Python, C++, Project Management',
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
                  _schoolController.text,
                  _degreeController.text,
                  _startDateController.text,
                  _isCurrent ? null : _endDateController.text,
                  _skillsController.text
                      .split(',')
                      .map((s) => s.trim())
                      .toList(),
                );
              }
            },
            child: Text(
              widget.existingEducation == null
                  ? 'Save Education'
                  : 'Update Education',
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class EducationCard extends StatelessWidget {
  final Map<String, dynamic> education;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const EducationCard({
    super.key,
    required this.education,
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
              education['degree'] ?? '',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              education['school'] ?? '',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              '${education['startDate']?.split('T').first ?? ''} - ${education['endDate']?.split('T').first ?? 'Present'}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),

            if (education['skills'] != null &&
                (education['skills'] as List).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 4,
                  children:
                      (education['skills'] as List)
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

void showAddEducationForm(BuildContext context, ProfileNotifier notifier) {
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
          child: EducationForm(
            onSave: (school, degree, startDate, endDate, skills) async {
              final education = {
                'school': school,
                'degree': degree,
                'startDate': startDate,
                'endDate': endDate,
                'skills': skills,
              };
              try {
                await notifier.addEducation(education);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Education added successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to add education: $e')),
                );
              }
            },
          ),
        ),
      );
    },
  );
}

void showEditEducationForm(
  BuildContext context,
  ProfileNotifier notifier,
  Map<String, dynamic> education,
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
          child: EducationForm(
            existingEducation: education,
            onSave: (school, degree, startDate, endDate, skills) async {
              final updatedEducation = {
                'school': school,
                'degree': degree,
                'startDate': startDate,
                'endDate': endDate,
                'skills': skills,
              };
              try {
                await notifier.updateEducation(
                  education['id'],
                  updatedEducation,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Education updated successfully'),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to update education: $e')),
                );
              }
            },
          ),
        ),
      );
    },
  );
}

class EducationSection extends ConsumerWidget {
  const EducationSection({super.key});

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
                'Education',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => showAddEducationForm(context, notifier),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (profile.education?.isEmpty ?? true)
            const Text('No education added yet')
          else
            ...profile.education!.map(
              (edu) => EducationCard(
                education: edu,
                onEdit: () => showEditEducationForm(context, notifier, edu),
                onDelete: () async {
                  try {
                    await notifier.deleteEducation(edu['id']);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Education deleted successfully'),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to delete education: $e')),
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

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Add other profile sections here
            EducationSection(),
          ],
        ),
      ),
    );
  }
}

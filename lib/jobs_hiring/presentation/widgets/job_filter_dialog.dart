import 'package:flutter/material.dart';

class JobFilterDialog extends StatefulWidget {
  final String? initialLocation;
  final String? initialEmploymentType;
  final String? initialWorkplaceType;
  final String? initialExperienceLevel;
  final double? initialSalaryMin;
  final double? initialSalaryMax;
  final String? initialIndustry;
  final void Function(
    String? location,
    String? employmentType,
    String? workplaceType,
    String? experienceLevel,
    double? salaryMin,
    double? salaryMax,
    String? industry,
  )
  onApply;

  const JobFilterDialog({
    super.key,
    this.initialLocation,
    this.initialEmploymentType,
    this.initialWorkplaceType,
    this.initialExperienceLevel,
    this.initialSalaryMin,
    this.initialSalaryMax,
    this.initialIndustry,
    required this.onApply,
  });

  @override
  State<JobFilterDialog> createState() => _JobFilterDialogState();
}

class _JobFilterDialogState extends State<JobFilterDialog> {
  late TextEditingController _locationController;
  late TextEditingController _employmentTypeController;
  late TextEditingController _workplaceTypeController;
  late TextEditingController _experienceLevelController;
  late TextEditingController _salaryMinController;
  late TextEditingController _salaryMaxController;
  late TextEditingController _industryController;

  @override
  void initState() {
    super.initState();
    _locationController = TextEditingController(text: widget.initialLocation);
    _employmentTypeController = TextEditingController(
      text: widget.initialEmploymentType,
    );
    _workplaceTypeController = TextEditingController(
      text: widget.initialWorkplaceType,
    );
    _experienceLevelController = TextEditingController(
      text: widget.initialExperienceLevel,
    );
    _salaryMinController = TextEditingController(
      text: widget.initialSalaryMin?.toString() ?? '',
    );
    _salaryMaxController = TextEditingController(
      text: widget.initialSalaryMax?.toString() ?? '',
    );
    _industryController = TextEditingController(text: widget.initialIndustry);
  }

  @override
  void dispose() {
    _locationController.dispose();
    _employmentTypeController.dispose();
    _workplaceTypeController.dispose();
    _experienceLevelController.dispose();
    _salaryMinController.dispose();
    _salaryMaxController.dispose();
    _industryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Jobs'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Location'),
            ),
            TextField(
              controller: _employmentTypeController,
              decoration: const InputDecoration(labelText: 'Employment Type'),
            ),
            TextField(
              controller: _workplaceTypeController,
              decoration: const InputDecoration(labelText: 'Workplace Type'),
            ),
            TextField(
              controller: _experienceLevelController,
              decoration: const InputDecoration(labelText: 'Experience Level'),
            ),
            TextField(
              controller: _salaryMinController,
              decoration: const InputDecoration(labelText: 'Minimum Salary'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _salaryMaxController,
              decoration: const InputDecoration(labelText: 'Maximum Salary'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _industryController,
              decoration: const InputDecoration(labelText: 'Industry'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final salaryMin =
                _salaryMinController.text.isNotEmpty
                    ? double.tryParse(_salaryMinController.text)
                    : null;
            final salaryMax =
                _salaryMaxController.text.isNotEmpty
                    ? double.tryParse(_salaryMaxController.text)
                    : null;
            widget.onApply(
              _locationController.text,
              _employmentTypeController.text,
              _workplaceTypeController.text,
              _experienceLevelController.text,
              salaryMin,
              salaryMax,
              _industryController.text,
            );
            Navigator.of(context).pop();
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

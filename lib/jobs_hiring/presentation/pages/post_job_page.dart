import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/presentation/blocs/employer_job_post/employer_job_post_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/employer_job_post/employer_job_post_event.dart';
import 'package:project/jobs_hiring/presentation/blocs/employer_job_post/employer_job_post_state.dart';

class PostJobPage extends StatelessWidget {
  final String token;
  final JobModel? job;

  const PostJobPage({super.key, required this.token, required this.job});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EmployerJobsBloc(context.read<JobRepository>()),
      child: _PostJobPageContent(token: token),
    );
  }
}

class _PostJobPageContent extends StatefulWidget {
  final String token;

  const _PostJobPageContent({required this.token});

  @override
  State<_PostJobPageContent> createState() => _PostJobPageState();
}

class _PostJobPageState extends State<_PostJobPageContent> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _industryController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryMinController = TextEditingController();
  final _salaryMaxController = TextEditingController();
  String? _employmentType;
  String? _workplaceType;
  String? _experienceLevel;
  final List<String> _responsibilities = [];
  final List<String> _qualifications = [];
  final _responsibilityController = TextEditingController();
  final _qualificationController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _industryController.dispose();
    _locationController.dispose();
    _salaryMinController.dispose();
    _salaryMaxController.dispose();
    _responsibilityController.dispose();
    _qualificationController.dispose();
    super.dispose();
  }

  void _submitForm(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final jobData = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'industry': _industryController.text,
        'location': _locationController.text,
        'employment_type': _employmentType!,
        'workplace_type': _workplaceType!,
        'experience_level': _experienceLevel!,
        'salary_min':
            _salaryMinController.text.isNotEmpty
                ? double.tryParse(_salaryMinController.text)
                : null,
        'salary_max':
            _salaryMaxController.text.isNotEmpty
                ? double.tryParse(_salaryMaxController.text)
                : null,
        'responsibilities':
            _responsibilities.isNotEmpty ? _responsibilities : null,
        'qualifications': _qualifications.isNotEmpty ? _qualifications : null,
      };

      context.read<EmployerJobsBloc>().add(
        PostJob(jobData: jobData, token: widget.token),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EmployerJobsBloc, EmployerJobsState>(
      listener: (context, state) {
        if (state is JobPostedSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Job posted successfully: ${state.job.title}'),
            ),
          );
          Navigator.pop(context);
        } else if (state is EmployerJobsError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${state.message}')));
          if (state.message.contains('Unauthorized')) {
            Navigator.pushReplacementNamed(context, '/login');
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Post a Job')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Job Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a job title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 5,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Industry
                TextFormField(
                  controller: _industryController,
                  decoration: const InputDecoration(
                    labelText: 'Industry',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter the industry';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Location
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Employment Type
                DropdownButtonFormField<String>(
                  value: _employmentType,
                  decoration: const InputDecoration(
                    labelText: 'Employment Type',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      ['Full-time', 'Part-time', 'Contract', 'Internship']
                          .map(
                            (type) => DropdownMenuItem<String>(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    setState(() {
                      _employmentType = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select an employment type';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Workplace Type
                DropdownButtonFormField<String>(
                  value: _workplaceType,
                  decoration: const InputDecoration(
                    labelText: 'Workplace Type',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      ['on-site', 'remote', 'hybrid']
                          .map(
                            (type) => DropdownMenuItem<String>(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    setState(() {
                      _workplaceType = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a workplace type';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Experience Level
                DropdownButtonFormField<String>(
                  value: _experienceLevel,
                  decoration: const InputDecoration(
                    labelText: 'Experience Level',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      ['Entry-level', 'Mid-level', 'Senior-level']
                          .map(
                            (level) => DropdownMenuItem<String>(
                              value: level,
                              child: Text(level),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    setState(() {
                      _experienceLevel = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select an experience level';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Salary Range
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _salaryMinController,
                        decoration: const InputDecoration(
                          labelText: 'Min Salary',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final salary = double.tryParse(value);
                            if (salary == null || salary < 0) {
                              return 'Enter a valid number';
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _salaryMaxController,
                        decoration: const InputDecoration(
                          labelText: 'Max Salary',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final salary = double.tryParse(value);
                            if (salary == null || salary < 0) {
                              return 'Enter a valid number';
                            }
                            final minSalary = double.tryParse(
                              _salaryMinController.text,
                            );
                            if (minSalary != null && salary < minSalary) {
                              return 'Max salary must be greater than min salary';
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Responsibilities
                const Text(
                  'Responsibilities',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _responsibilityController,
                        decoration: const InputDecoration(
                          labelText: 'Add Responsibility',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        if (_responsibilityController.text.isNotEmpty) {
                          setState(() {
                            _responsibilities.add(
                              _responsibilityController.text,
                            );
                            _responsibilityController.clear();
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_responsibilities.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children:
                        _responsibilities
                            .asMap()
                            .entries
                            .map(
                              (entry) => Chip(
                                label: Text(entry.value),
                                onDeleted: () {
                                  setState(() {
                                    _responsibilities.removeAt(entry.key);
                                  });
                                },
                              ),
                            )
                            .toList(),
                  ),
                const SizedBox(height: 16),
                // Qualifications
                const Text(
                  'Qualifications',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _qualificationController,
                        decoration: const InputDecoration(
                          labelText: 'Add Qualification',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        if (_qualificationController.text.isNotEmpty) {
                          setState(() {
                            _qualifications.add(_qualificationController.text);
                            _qualificationController.clear();
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_qualifications.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children:
                        _qualifications
                            .asMap()
                            .entries
                            .map(
                              (entry) => Chip(
                                label: Text(entry.value),
                                onDeleted: () {
                                  setState(() {
                                    _qualifications.removeAt(entry.key);
                                  });
                                },
                              ),
                            )
                            .toList(),
                  ),
                const SizedBox(height: 24),
                Center(
                  child: BlocBuilder<EmployerJobsBloc, EmployerJobsState>(
                    builder: (context, state) {
                      return ElevatedButton(
                        onPressed:
                            state is EmployerJobsLoading
                                ? null
                                : () => _submitForm(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A66C2),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 12,
                          ),
                        ),
                        child:
                            state is EmployerJobsLoading
                                ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                                : const Text('Post Job'),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class EditProfileDialog extends StatelessWidget {
  final String name;
  final String bio;
  final String location;
  final String workExperience;
  final String education;
  final List<String> skills;
  final String industry;
  final Function(String) onUpdateName;
  final Function(String) onUpdateBio;
  final Function(String) onUpdateLocation;
  final Function(String) onUpdateWorkExperience;
  final Function(String) onUpdateEducation;
  final Function(List<String>) onUpdateSkills;
  final Function(String) onUpdateIndustry;

  const EditProfileDialog({
    super.key,
    required this.name,
    required this.bio,
    required this.location,
    required this.workExperience,
    required this.education,
    required this.skills,
    required this.industry,
    required this.onUpdateName,
    required this.onUpdateBio,
    required this.onUpdateLocation,
    required this.onUpdateWorkExperience,
    required this.onUpdateEducation,
    required this.onUpdateSkills,
    required this.onUpdateIndustry,
  });

  @override
  Widget build(BuildContext context) {
    final TextEditingController nameController = TextEditingController(
      text: name,
    );
    final TextEditingController bioController = TextEditingController(
      text: bio,
    );
    final TextEditingController locationController = TextEditingController(
      text: location,
    );
    final TextEditingController workExperienceController =
        TextEditingController(text: workExperience);
    // final TextEditingController educationController = TextEditingController(text: education);
    // final TextEditingController skillsController = TextEditingController(text: skills.join(', '));
    final TextEditingController industryController = TextEditingController(
      text: industry,
    );

    return AlertDialog(
      title: Text('Edit Profile'),
      content: SingleChildScrollView(
        child: Column(
          children: [
            _buildTextField(nameController, 'Name'),
            _buildTextField(bioController, 'Bio'),
            _buildTextField(locationController, 'Location'),
            _buildTextField(workExperienceController, 'Work Experience'),
            // _buildTextField(educationController, 'Education'),
            // _buildTextField(skillsController, 'Skills (comma separated)'),
            _buildTextField(industryController, 'Industry'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            onUpdateName(nameController.text);
            onUpdateBio(bioController.text);
            onUpdateLocation(locationController.text);
            onUpdateWorkExperience(workExperienceController.text);
            // onUpdateEducation(educationController.text);
            // onUpdateSkills(skillsController.text.split(', ').toList());
            onUpdateIndustry(industryController.text);
            Navigator.of(context).pop();
          },
          child: Text('Update'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel'),
        ),
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

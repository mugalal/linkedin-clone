import 'package:flutter/material.dart';

class SkillsPage extends StatefulWidget {
  const SkillsPage({super.key});

  @override
  _SkillsPageState createState() => _SkillsPageState();
}

class _SkillsPageState extends State<SkillsPage> {
  List<String> _selectedSkills = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Skills')),
      body: Center(
        child: SkillsDropdown(
          selectedSkills: _selectedSkills,
          onSave: (selectedSkills) {
            setState(() {
              _selectedSkills = selectedSkills;
            });
            debugPrint('Selected Skills: $_selectedSkills');
          },
        ),
      ),
    );
  }
}

// Show Add Skills Form (with manual entry)
void showAddSkillsForm(BuildContext context, Function(String) onSave) {
  final TextEditingController manualSkillController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Skill',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              TextField(
                controller: manualSkillController,
                decoration: InputDecoration(
                  labelText: 'Enter Skill Manually',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  final skill = manualSkillController.text.trim();
                  if (skill.isNotEmpty) {
                    onSave(skill);
                    Navigator.pop(context);
                  } else {
                    print('No skill entered');
                  }
                },
                child: Text('Add Skill'),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class SkillsDropdown extends StatefulWidget {
  final List<String> selectedSkills;
  final Function(List<String>) onSave;

  const SkillsDropdown({
    super.key,
    required this.selectedSkills,
    required this.onSave,
  });

  @override
  SkillsDropdownState createState() => SkillsDropdownState();
}

class SkillsDropdownState extends State<SkillsDropdown> {
  List<String> _selectedSkills = [];
  final List<String> _allSkills = [
    'JavaScript',
    'React',
    'Node.js',
    'Python',
    'SQL',
    'Dart',
    'Flutter',
    'Agile Methodologies',
    'Project Management',
    'Team Leadership',
  ];

  @override
  void initState() {
    super.initState();
    _selectedSkills = List.from(widget.selectedSkills);
  }

  void _addSkill(String skill) {
    setState(() {
      if (!_allSkills.contains(skill)) {
        _allSkills.add(skill);
      }
      if (!_selectedSkills.contains(skill)) {
        _selectedSkills.add(skill);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Skills',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          DropdownButtonFormField<String>(
            items:
                _allSkills.map((String skill) {
                  return DropdownMenuItem<String>(
                    value: skill,
                    child: Text(skill),
                  );
                }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                _addSkill(newValue);
              }
            },
            decoration: InputDecoration(
              labelText: 'Skills',
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children:
                _selectedSkills.map((skill) {
                  return Chip(
                    label: Text(skill),
                    onDeleted: () {
                      setState(() {
                        _selectedSkills.remove(skill);
                      });
                    },
                  );
                }).toList(),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              widget.onSave(_selectedSkills);
            },
            child: Text('Save Skills'),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed:
                () => showAddSkillsForm(context, (newSkill) {
                  _addSkill(newSkill);
                }),
            child: Text('Add Custom Skill'),
          ),
        ],
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(home: SkillsPage()));
}

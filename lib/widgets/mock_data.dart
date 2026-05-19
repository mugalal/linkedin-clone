class MockData {
  final String name = "";
  final String bio = "";
  final String location = "";
  final String workExperience = "";
  final String education = "";
  final List<String> skills = [];
  final String industry = "";

  final List<String> educationLevels = [
    'Cairo University',
    'Ain Shams University',
    'Alexandria University',
    'Assiut University',
    'Mansoura University',
    'Zagazig University',
    'Tanta University',
    'Benha University',
    'Minia University',
    'Sohag University',
    'Beni Suef University',
    'Fayoum University',
    'Helwan University',
    'The American University in Cairo',
    'German University in Cairo',
    'British University in Egypt',
    'October 6 University',
    'Misr International University',
    'Future University in Egypt',
    'Nile University',
    'Egyptian Russian University',
    'Arab Academy for Science, Technology & Maritime Transport',
    'Ahram Canadian University',
    'Pharos University in Alexandria',
    'Nahda University',
    'Delta University for Science and Technology',
  ];

  final List<String> skillsList = [
    'Flutter',
    'Dart',
    'React',
    'Python',
    'Java',
    'SQL',
    'Machine Learning',
    'Data Analysis',
    'UI/UX Design',
  ];

  final List<String> usersToFollow = List.generate(4, (index) {
    const firstNames = [
      "Alice",
      "Bob",
      "Charlie",
      "Diana",
      "Eve",
      "Frank",
      "Grace",
      "Hank",
      "Ivy",
      "Jack",
      "Kara",
      "Leo",
      "Mona",
      "Nate",
      "Olivia",
      "Paul",
      "Quincy",
      "Rita",
      "Steve",
      "Tina",
    ];
    const lastNames = [
      "Johnson",
      "Smith",
      "Brown",
      "Prince",
      "Miller",
      "Davis",
      "Wilson",
      "Moore",
      "Taylor",
      "Anderson",
      "Thomas",
      "Jackson",
      "White",
      "Harris",
      "Martin",
      "Thompson",
      "Garcia",
      "Martinez",
      "Robinson",
      "Clark",
    ];
    final firstName = firstNames[index % firstNames.length];
    final lastName = lastNames[index % lastNames.length];
    return "$firstName $lastName";
  });
}

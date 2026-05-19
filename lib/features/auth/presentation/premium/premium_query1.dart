import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:project/features/auth/presentation/premium/premium_query2.dart';
import 'package:project/features/auth/presentation/settings_page.dart';

import '../../../../core/services/auth_service.dart';

class PremiumQuery1 extends StatefulWidget {
  const PremiumQuery1({super.key});

  @override
  State<PremiumQuery1> createState() => _PremiumQuery1State();
}

class _PremiumQuery1State extends State<PremiumQuery1> {
  int? _selectedIndex; // Tracks which option is selected (null = none selected)
  bool isLoading = true;
  bool isPremium = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    final apiUrl = dotenv.env['API_URL'];
    final token = await UserSessionService().token;
    print('Token: $token');
    print('API URL: $apiUrl');

    if (token == null || token.isEmpty) {
      setState(() {
        errorMessage = 'No auth token found.';
        isLoading = false;
      });
      return;
    }
    try {
      final response = await http.get(
        Uri.parse('$apiUrl/api/profiles/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final profile = data['profile'];
        setState(() {
          isPremium = profile['is_premium'] == true;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load profile: ${response.body}';
          print(errorMessage);
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  final List<String> _options = [
    'For my personal goals',
    'For my job',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (errorMessage != null) {
      return Scaffold(body: Center(child: Text(errorMessage!)));
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'SFProDisplay', // Use your custom font
      ),
      home: Scaffold(
        backgroundColor: Colors.white,
        body:
            !isPremium
                ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),

                      // Top LinkedIn Style Banner
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          InkWell(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SettingsPage(),
                                ),
                              );
                            },
                            child: Icon(
                              Icons.close,
                              color: Colors.black,
                              size: 25,
                            ),
                          ),
                          const SizedBox(height: 30),
                          LinearProgressIndicator(
                            value: 0.3,
                            backgroundColor: Colors.grey[300],
                            color: Colors.green[700],
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.amber,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                "PREMIUM",
                                style: TextStyle(
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      const SizedBox(height: 16),
                      const Text(
                        'Mohamed, which of these best describes your primary goal for using Premium?',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "We'll recommend the right plan for you.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF606060),
                        ),
                      ),
                      const SizedBox(height: 32),
                      ..._options.asMap().entries.map((entry) {
                        final index = entry.key;
                        final option = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildOption(
                            option,
                            isSelected: _selectedIndex == index,
                            onChanged: (selected) {
                              setState(() {
                                _selectedIndex = selected ? index : null;
                              });
                            },
                          ),
                        );
                      }).toList(),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0A7AFF),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            // Disable button if no option is selected
                            foregroundColor:
                                _selectedIndex == null
                                    ? Colors.white.withOpacity(0.5)
                                    : Colors.white,
                          ),
                          onPressed:
                              _selectedIndex != null
                                  ? () {
                                    print(
                                      'Selected: ${_options[_selectedIndex!]}',
                                    );
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => PremiumQuery2(),
                                      ),
                                    );
                                  }
                                  : null,
                          child: const Text(
                            'Next',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                )
                : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'You are already a premium user.',
                        style: TextStyle(fontSize: 18, color: Colors.black87),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text('return'),
                      ),
                    ],
                  ),
                ),
      ),
    );
  }

  Widget _buildOption(
    String text, {
    required bool isSelected,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!isSelected),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color:
                isSelected ? const Color(0xFF0A7AFF) : const Color(0xFFE0E0E0),
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          title: Text(
            text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          trailing: Checkbox(
            value: isSelected,
            onChanged: (value) => onChanged(value ?? false),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            side: BorderSide(
              color:
                  isSelected
                      ? const Color(0xFF0A7AFF)
                      : const Color(0xFFE0E0E0),
              width: 1.5,
            ),
            fillColor: MaterialStateProperty.resolveWith<Color>(
              (states) =>
                  isSelected ? const Color(0xFF0A7AFF) : Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }
}

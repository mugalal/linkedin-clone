import 'package:flutter/material.dart';
import 'package:project/features/auth/presentation/premium/premium_offer_page.dart';
import 'package:project/features/auth/presentation/premium/premium_page.dart';
import 'package:project/features/auth/presentation/settings_page.dart';

class PremiumQuery3 extends StatefulWidget {
  const PremiumQuery3({super.key});

  @override
  State<PremiumQuery3> createState() => _PremiumQuery3State();
}

class _PremiumQuery3State extends State<PremiumQuery3> {
  int? _selectedIndex;

  final List<String> _options = [
    'See my profile views',
    'See jobs where I\'m a top applicant',
    'Get resume help',
    'Stand out when I apply to jobs',
    'Allow recruiters to contact me',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'SFProDisplay'),
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                        child: Icon(Icons.close, color: Colors.black, size: 25),
                      ),
                      const SizedBox(height: 30),
                      LinearProgressIndicator(
                        value: 0.9,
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
                    "You're 2.6x more likely to get hired with Premium. What's key to your job search?",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "We'll recommend the right plan for you.",
                    style: TextStyle(fontSize: 16, color: Color(0xFF606060)),
                  ),
                  const SizedBox(height: 32),
                  ..._options.asMap().entries.map((entry) {
                    final index = entry.key;
                    final option = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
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
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A7AFF),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        foregroundColor:
                            _selectedIndex == null
                                ? Colors.white.withOpacity(0.5)
                                : Colors.white,
                      ),
                      onPressed:
                          _selectedIndex != null
                              ? () {
                                print('Selected: ${_options[_selectedIndex!]}');
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PremiumOfferPage(),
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
            ),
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

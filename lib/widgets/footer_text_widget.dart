import 'package:flutter/material.dart';

class FooterTextWidget extends StatelessWidget {
  final String questionText;
  final String actionText;
  final VoidCallback onTap;

  const FooterTextWidget({
    super.key,
    required this.questionText,
    required this.actionText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10), // Adjust spacing
      child: Column(
        children: [
          const Divider(
            color: Colors.grey,
            thickness: 1,
            indent: 40,
            endIndent: 40,
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onTap, // Navigate on tap
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: questionText,
                    style: const TextStyle(color: Colors.black54, fontSize: 16),
                  ),
                  TextSpan(
                    text: " $actionText",
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none, // No underline
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

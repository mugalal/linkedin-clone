import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';

class SuggestedForYou extends StatelessWidget {
  final Function(String summary) onSaveSummary; // Callback to save the summary

  const SuggestedForYou({super.key, required this.onSaveSummary});

  @override
  Widget build(BuildContext context) {
    final TextEditingController summaryController = TextEditingController();
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: DottedBorder(
        color: Colors.grey,
        strokeWidth: 1,
        borderType: BorderType.RRect,
        radius: Radius.circular(8),
        dashPattern: [6, 3], // Length and gap of dashes
        child: Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Suggested for You',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              SizedBox(height: 8),
              Text(
                'Write a summary to highlight your personality or work experience. Members who include a summary receive up to 3.9 times as many profile views.',
              ),
              SizedBox(height: 12),
              TextField(
                controller: summaryController,
                decoration: InputDecoration(
                  hintText: 'Add a summary',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3, // Adjust as needed
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  onSaveSummary(summaryController.text); // Save the summary
                  summaryController.clear(); // Clear the input field
                },
                child: Text('Add a summary'),
              ),
              SizedBox(height: 12),
              Text(
                'Your Summary:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                summaryController.text.isNotEmpty
                    ? summaryController.text
                    : 'No summary added yet.',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

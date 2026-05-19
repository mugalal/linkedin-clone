import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';

class DottedSectionCard extends StatelessWidget {
  final String title;
  final TextEditingController controller;
  final Function() onSavePressed;

  const DottedSectionCard({
    super.key,
    required this.title,
    required this.controller,
    required this.onSavePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: DottedBorder(
        color: Colors.grey,
        strokeWidth: 1,
        borderType: BorderType.RRect,
        radius: Radius.circular(8),
        dashPattern: [6, 3], // Length and gap of dashes
        child: Container(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Enter your $title here',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3, // Adjust as needed
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: onSavePressed,
                child: Text('Save $title'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

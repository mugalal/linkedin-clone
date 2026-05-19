import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';

class Activity extends StatelessWidget {
  final int followers;
  final Function() onCreatePostPressed;
  final Function() onShowAllActivityPressed;

  const Activity({
    super.key,
    required this.followers,
    required this.onCreatePostPressed,
    required this.onShowAllActivityPressed,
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
                'Activity',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              SizedBox(height: 8),
              Text('$followers followers'),
              SizedBox(height: 12),
              Text("You haven't posted yet."),
              Text('Posts you share will be displayed here.'),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: onCreatePostPressed,
                child: Text('Create a post'),
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: onShowAllActivityPressed,
                child: Text('Show all activity'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

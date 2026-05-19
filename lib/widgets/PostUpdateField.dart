import 'package:flutter/material.dart';

class Postupdatefield extends StatelessWidget {
  const Postupdatefield({super.key});

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Share an update about your company...',
        border: OutlineInputBorder(),
      ),
      maxLines: 3,
    );
  }
}

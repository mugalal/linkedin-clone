import 'package:flutter/material.dart';

class Updateslist extends StatelessWidget {
  const Updateslist({super.key});

  static const _updates = [
    _UpdateItem(
      title: 'Hiring activity',
      body: 'Companies in your network posted new engineering roles today.',
    ),
    _UpdateItem(
      title: 'Network growth',
      body:
          'Reconnect with people you may know and grow your professional network.',
    ),
    _UpdateItem(
      title: 'Profile momentum',
      body: 'Add recent experience and skills to improve profile discovery.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _updates.length,
      itemBuilder: (context, index) {
        final update = _updates[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  update.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(update.body),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _UpdateItem {
  const _UpdateItem({required this.title, required this.body});

  final String title;
  final String body;
}

import 'package:flutter/material.dart';
import 'package:project/model/appModel.dart';

class ApplicationDetailScreen extends StatelessWidget {
  final JobApplication application;

  const ApplicationDetailScreen({super.key, required this.application});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Application from ${application.applicantName}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: CircleAvatar(
                radius: 30,
                backgroundImage: NetworkImage(
                  application.applicantProfileImage,
                ),
              ),
              title: Text(application.applicantName),
              subtitle: Text(application.applicantEmail),
            ),
            const SizedBox(height: 20),
            const Text(
              'Cover Letter',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(application.coverLetter),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text('Download Resume'),
              onPressed: () {
                // Implement download functionality
                _downloadResume(application.resumeUrl);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _downloadResume(String url) {
    // Implement resume download logic
    debugPrint('Downloading resume from $url');
  }
}

import 'package:flutter/material.dart';
import 'package:project/data/domain/company_profile.dart';

class JobDetailPage extends StatelessWidget {
  final JobPostViewer jobPosting;

  const JobDetailPage({super.key, required this.jobPosting});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(jobPosting.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              jobPosting.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              jobPosting.subTitle,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text('Location: ${jobPosting.location}'),
            const SizedBox(height: 8),
            Text('Type: ${jobPosting.type}'),
            const SizedBox(height: 8),
            Text('Posted: ${jobPosting.postedDateFormatted}'),
            const SizedBox(height: 16),
            Text(
              'Description:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(jobPosting.jobDescription),
            const SizedBox(height: 16),
            Text(
              'Responsibilities:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            for (var responsibility in jobPosting.responsibilities)
              Text('- $responsibility'),
            const SizedBox(height: 16),
            Text(
              'Qualifications:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            for (var qualification in jobPosting.qualifications)
              Text('- $qualification'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Implement application submission logic
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Application submitted for ${jobPosting.title}',
                    ),
                  ),
                );
              },
              child: Text('Apply Now'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:project/jobs_hiring/presentation/widgets/JobPostingCard.dart';

class JobActions {
  const JobActions(); // No BLoC dependency

  Widget buildActions(
    BuildContext context,
    String jobId,
    JobPostingCard jobPosting, { // Adjusted to accept JobPostingCard

    required VoidCallback onViewApplications,
    required int applicantsCount,
    required String token,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder:
                      (context) => AlertDialog(
                        title: const Text('Confirm Delete'),
                        content: const Text(
                          'Are you sure you want to delete this job posting?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text(
                              'Delete',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                );
              },
              tooltip: 'Delete Job',
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: onViewApplications,
          icon: const Icon(Icons.group),
          label: Text('$applicantsCount Applicants'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ],
    );
  }
}

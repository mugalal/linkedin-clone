import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/presentation/pages/saved_jobs_page.dart';

class SavedJobCard extends StatelessWidget {
  final JobModel job;
  final String token;
  final VoidCallback? onUnsave; // Callback for unsave action
  final VoidCallback? onTap; // Callback for tap action

  const SavedJobCard({
    super.key,
    required this.job,
    required this.token,
    this.onUnsave,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return GestureDetector(
      onTap: onTap, // Use the provided onTap callback for navigation
      child: Card(
        margin: EdgeInsets.symmetric(
          vertical: isMobile ? 8 : 12,
          horizontal: isMobile ? 8 : 16,
        ),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                job.title ?? '',
                style: TextStyle(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              if (job.companyName != null) ...[
                const SizedBox(height: 4),
                Text(
                  job.companyName!,
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: isMobile ? 14 : 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: isMobile ? 16 : 18,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          job.location ?? '',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: isMobile ? 12 : 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: isMobile ? 16 : 18,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        job.createdAt != null
                            ? _formatDate(job.createdAt ?? DateTime.now())
                            : 'Unknown',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: isMobile ? 12 : 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (job.workplaceType == 'on-site')
                    _buildWorkTypeChip('On-site', isMobile),
                  if (job.workplaceType == 'remote')
                    _buildWorkTypeChip('Remote', isMobile),
                  if (job.employmentType != null)
                    _buildWorkTypeChip(job.employmentType!, isMobile),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A66C2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 8 : 10,
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        if (onTap != null)
                          onTap!(); // Trigger navigation to details
                      },
                      child: Text(
                        'View Details',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: isMobile ? 14 : 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.bookmark,
                          color: Color(
                            0xFF0A66C2,
                          ), // Always filled since this is a saved job
                          size: 24,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          if (onUnsave != null) {
                            onUnsave!(); // Trigger unsave action
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Job unsaved'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          }
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.list,
                          color: Colors.grey[600],
                          size: isMobile ? 24 : 28,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => SavedJobsScreen(token: token),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkTypeChip(
    String label,
    bool isMobile, {
    Color? backgroundColor,
  }) {
    return Chip(
      label: Text(label),
      backgroundColor: backgroundColor ?? const Color(0xFFE7F3FF),
      labelPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 6 : 8,
        vertical: 2,
      ),
      labelStyle: TextStyle(
        fontSize: isMobile ? 10 : 12,
        color: const Color(0xFF0A66C2),
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF0A66C2), width: 1),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date); // Example format
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:project/model/job_action.dart';

class JobPostingCard extends StatelessWidget {
  final String id;
  final String title;
  final String description;
  final String location;
  final String? employmentType;
  final double? salary;
  final String? experienceLevel;
  final bool isActive;
  final String companyId;
  final String? companyName;
  final DateTime createdAt;
  final VoidCallback onViewApplications;
  final JobActions jobActions;
  final String token;

  const JobPostingCard({
    super.key,
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    this.employmentType,
    this.salary,
    this.experienceLevel,
    required this.isActive,
    required this.companyId,
    this.companyName,
    required this.createdAt,
    required this.onViewApplications,
    required this.jobActions,
    required this.token,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Card(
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
              title,
              style: TextStyle(
                fontSize: isMobile ? 18 : 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            if (companyName != null) ...[
              Text(
                companyName!,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
            ],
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
                    Text(
                      location,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: isMobile ? 12 : 14,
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
                      DateFormat('dd/MM/yyyy').format(createdAt),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: isMobile ? 12 : 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (employmentType != null)
                  _buildWorkTypeChip(employmentType!, isMobile),
                if (experienceLevel != null)
                  _buildWorkTypeChip(experienceLevel!, isMobile),
                if (salary != null)
                  _buildWorkTypeChip(
                    '\$${salary!.toStringAsFixed(2)}',
                    isMobile,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            jobActions.buildActions(
              context,
              id,
              this,
              onViewApplications: onViewApplications,
              applicantsCount:
                  0, // Placeholder; replace with actual count if available
              token: token,
            ),
          ],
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
}

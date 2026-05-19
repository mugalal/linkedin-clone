import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:project/core/models/updatecompany_model.dart';
import 'package:project/routes/app_routes.dart';

class CompanyUpdateCard extends StatelessWidget {
  final CompanyUpdateModel update;
  final String companyLogoUrl;
  final String companyName;
  final String? token; // Add token for navigation
  final String? userId; // Add userId for navigation

  const CompanyUpdateCard({
    super.key,
    required this.update,
    required this.companyLogoUrl,
    required this.companyName,
    this.token,
    this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(isMobile ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: isMobile ? 20 : 24,
                      backgroundImage: NetworkImage(companyLogoUrl),
                      backgroundColor: Colors.grey[200],
                      onBackgroundImageError:
                          (exception, stackTrace) => const Icon(
                            Icons.business,
                            color: Colors.grey,
                            size: 24,
                          ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (token == null || userId == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Authentication token or user ID not found. Please log in again.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              Navigator.pushNamed(
                                context,
                                AppRoutes.companyUser,
                                arguments: {'userId': userId, 'token': token},
                              );
                            },
                            child: Text(
                              companyName,
                              style: TextStyle(
                                fontSize: isMobile ? 14 : 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0A66C2),
                                fontFamily: 'Roboto',
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat(
                              'MMMM dd, yyyy • HH:mm',
                            ).format(update.createdAt),
                            style: TextStyle(
                              fontSize: isMobile ? 12 : 13,
                              color: Colors.grey[600],
                              fontFamily: 'Roboto',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.more_horiz,
                      color: Colors.grey[600],
                      size: isMobile ? 20 : 24,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  update.title,
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    fontFamily: 'Roboto',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  update.content,
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 15,
                    color: Colors.black87,
                    height: 1.4,
                    fontFamily: 'Roboto',
                  ),
                ),
                if (update.mediaUrl != null) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      update.mediaUrl!,
                      width: double.infinity,
                      height: isMobile ? 180 : 240,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (context, error, stackTrace) => Container(
                            height: 180,
                            color: Colors.grey[200],
                            child: const Center(
                              child: Icon(Icons.error, color: Colors.grey),
                            ),
                          ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.comment_outlined,
                          size: isMobile ? 16 : 18,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Comment',
                          style: TextStyle(
                            fontSize: isMobile ? 13 : 14,
                            color: Colors.grey[600],
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.share_outlined,
                          size: isMobile ? 16 : 18,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Share',
                          style: TextStyle(
                            fontSize: isMobile ? 13 : 14,
                            color: Colors.grey[600],
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(height: 8, color: Colors.grey[200]),
        ],
      ),
    );
  }
}

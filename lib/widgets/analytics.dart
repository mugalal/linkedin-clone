import 'package:flutter/material.dart';

class AnalyticsCard extends StatelessWidget {
  final int profileViews;
  final int postImpressions;
  final int searchAppearances;
  final VoidCallback onShowAllAnalyticsPressed;

  const AnalyticsCard({
    super.key,
    required this.profileViews,
    required this.postImpressions,
    required this.searchAppearances,
    required this.onShowAllAnalyticsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analytics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Profile Views: $profileViews'),
                    Text('Post Impressions: $postImpressions'),
                    Text('Search Appearances: $searchAppearances'),
                  ],
                ),
                ElevatedButton(
                  onPressed: onShowAllAnalyticsPressed,
                  child: Text('Show All'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildAnalyticsItem(String label, int value, IconData icon) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.grey[700]), // Add icon
                SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
              ],
            ),
            Text(
              value.toString(),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        LinearProgressIndicator(
          value: value / 1000, // Example: 1000 is the max value
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        ),
      ],
    ),
  );
}

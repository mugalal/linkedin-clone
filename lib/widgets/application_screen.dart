// import 'package:flutter/material.dart';
// import 'package:project/model/appModel.dart';
// import 'package:project/widgets/app_details_screen.dart';

// class ApplicationsScreen extends StatelessWidget {
//   final String jobId;
//   final List<JobApplication> applications;
//   final Function(String applicationId, String newStatus) onApplicationStatusChanged;

//   const ApplicationsScreen({
//     super.key,
//     required this.jobId,
//     required this.applications,
//     required this.onApplicationStatusChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Applications for Job #$jobId'),
//       ),
//       body: applications.isEmpty
//           ? const Center(child: Text('No applications yet'))
//           : ListView.builder(
//               itemCount: applications.length,
//               itemBuilder: (context, index) {
//                 final app = applications[index];
//                 return Card(
//                   margin: const EdgeInsets.all(8),
//                   child: ListTile(
//                     leading: CircleAvatar(
//                       backgroundImage: NetworkImage(app.applicantProfileImage),
//                     ),
//                     title: Text(app.applicantName),
//                     subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(app.applicantEmail),
//                         Text('Status: ${app.status}'),
//                       ]
//                     ),
//                     trailing: DropdownButton<String>(
//                       value: app.status,
//                       items: const [
//                         DropdownMenuItem(
//                           value: 'pending',
//                           child: Text('Pending'),
//                         ),
//                         DropdownMenuItem(
//                           value: 'reviewed',
//                           child: Text('Reviewed'),
//                         ),
//                         DropdownMenuItem(
//                           value: 'rejected',
//                           child: Text('Rejected'),
//                         ),
//                         DropdownMenuItem(
//                           value: 'hired',
//                           child: Text('Hired'),
//                         ),
//                       ],
//                       onChanged: (newStatus) {
//                         if (newStatus != null) {
//                           onApplicationStatusChanged(app.id, newStatus);
//                         }
//                       },
//                     ),
//                     onTap: () {
//                       // View application details
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => ApplicationDetailScreen(
//                             application: app,
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 );
//               },
//             ),
//     );
//   }
// }
import 'package:flutter/material.dart';

class ApplicationsPage extends StatelessWidget {
  final String jobId;
  final List<Map<String, dynamic>> applications;
  final Function(String applicationId, String newStatus)
  onApplicationStatusChanged;

  const ApplicationsPage({
    Key? key,
    required this.jobId,
    required this.applications,
    required this.onApplicationStatusChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Applications for Job $jobId")),
      body: ListView.builder(
        itemCount: applications.length,
        itemBuilder: (context, index) {
          final app = applications[index];
          return ListTile(
            title: Text(app['name'] ?? 'Unknown'),
            subtitle: Text(app['email'] ?? ''),
            trailing: DropdownButton<String>(
              value: app['status'] ?? 'pending',
              items:
                  ['pending', 'accepted', 'rejected']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
              onChanged: (value) {
                if (value != null) {
                  onApplicationStatusChanged(app['id'], value);
                }
              },
            ),
          );
        },
      ),
    );
  }
}

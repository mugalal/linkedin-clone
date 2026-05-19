// import 'package:flutter/material.dart';
import 'package:flutter/material.dart';

class PagesAlsoViewedWidget extends StatefulWidget {
  const PagesAlsoViewedWidget({super.key});

  @override
  _PagesAlsoViewedWidgetState createState() => _PagesAlsoViewedWidgetState();
}

class _PagesAlsoViewedWidgetState extends State<PagesAlsoViewedWidget> {
  // List of companies with their initial data
  final List<Map<String, String>> viewedPages = [
    {
      'name': 'Emirates NBD',
      'industry': 'Banking',
      'followers': '1,159,755 followers',
    },
    {
      'name': 'First Abu Dhabi Bank (FAB)',
      'industry': 'Banking',
      'followers': '997,642 followers',
    },
  ];

  // Map to track follow state for each company
  late Map<String, bool> _followStates;

  @override
  void initState() {
    super.initState();
    // Initialize follow states for each company (default to false)
    _followStates = {for (var page in viewedPages) page['name']!: false};
  }

  void _toggleFollow(String companyName) {
    setState(() {
      // Toggle the follow state for the given company
      _followStates[companyName] = !_followStates[companyName]!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pages people also viewed',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            children: [
              for (int i = 0; i < viewedPages.length; i++) ...[
                _buildCompanyCard(viewedPages[i]),
                if (i <
                    viewedPages.length -
                        1) // Add divider except for the last item
                  Divider(height: 1, thickness: 1, color: Colors.grey[300]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompanyCard(Map<String, String> company) {
    final companyName = company['name']!;
    final isFollowing = _followStates[companyName]!;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.business, color: Colors.grey),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      company['name']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      company['industry']!,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            company['followers']!,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const SizedBox(height: 12),
          // Updated Follow button with toggle functionality
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton(
              onPressed: () => _toggleFollow(companyName),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                side: BorderSide(color: Colors.black, width: 1.5),
                //foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isFollowing ? Icons.check : Icons.add,
                    size: 16,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isFollowing ? 'Following' : 'Follow',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// class PagesAlsoViewedWidget extends StatelessWidget {
//   const PagesAlsoViewedWidget({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final viewedPages = [
//       {
//         'name': 'Emirates NBD',
//         'industry': 'Banking',
//         'followers': '1,159,755 followers',
//       },
//       {
//         'name': 'First Abu Dhabi Bank (FAB)',
//         'industry': 'Banking',
//         'followers': '997,642 followers',
//       },
//     ];

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Pages people also viewed',
//           style: TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//           ),
//         ),
//         const SizedBox(height: 16),
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(color: Colors.grey[300]!),
//           ),
//           child: Column(
//             children: [
//               for (int i = 0; i < viewedPages.length; i++) ...[
//                 _buildCompanyCard(viewedPages[i]),
//                 if (i < viewedPages.length - 1) // Add divider except for the last item
//                   Divider(
//                     height: 1,
//                     thickness: 1,
//                     color: Colors.grey[300],
//                   ),
//               ],
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildCompanyCard(Map<String, String> company) {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 48,
//                 height: 48,
//                 decoration: BoxDecoration(
//                   color: Colors.blue[100],
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Icon(Icons.business, color: Colors.blue[800]),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       company['name']!,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w600,
//                         fontSize: 14,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       company['industry']!,
//                       style: TextStyle(
//                         color: Colors.grey[600],
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 12),

//           Text(
//             company['followers']!,
//             style: TextStyle(
//               color: Colors.grey[600],
//               fontSize: 12,
//             ),
//           ),
//           const SizedBox(height: 12),
//           SizedBox(
//             width: double.infinity,
//             child: OutlinedButton(
//               style: OutlinedButton.styleFrom(
//                 side: const BorderSide(color: Colors.grey),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//               ),
//               onPressed: () {},
//               child: const Text(
//                 '+ Follow',
//                 style: TextStyle(color: Colors.grey),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:project/routes/app_routes.dart';

class GoogleAuthProcessingScreen extends StatelessWidget {
  const GoogleAuthProcessingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Simulate a 3-second delay for the "sign-in process"
    Future.delayed(const Duration(seconds: 3), () {
      // Navigate to the home (dashboard) screen after processing
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0077B5), // LinkedIn blue
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // LinkedIn Logo or App Logo
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    "in",
                    style: TextStyle(
                      color: Color(0xFF0077B5),
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              // Processing indicator
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              const SizedBox(height: 24),
              // Status text
              const Text(
                "Signing you in...",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:project/routes/app_routes.dart';

// class GoogleAuthProcessingScreen extends StatelessWidget {
//   const GoogleAuthProcessingScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     // Simulate a 3-second delay for the "sign-in process"
//     Future.delayed(const Duration(seconds: 3), () {
//       // Navigate to the home (dashboard) screen after processing
//       Navigator.of(context).pushReplacementNamed(AppRoutes.home);
//     });

//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           color: Color(0xFF0077B5), // LinkedIn blue
//         ),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               // LinkedIn Logo or App Logo
//               Container(
//                 width: 80,
//                 height: 80,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: const Center(
//                   child: Text(
//                     "in",
//                     style: TextStyle(
//                       color: Color(0xFF0077B5),
//                       fontSize: 48,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 48),
//               // Processing indicator
//               const CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//               ),
//               const SizedBox(height: 24),
//               // Status text
//               const Text(
//                 "Signing you in...",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 18,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

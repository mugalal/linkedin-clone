// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:project/widgets/linkedin_logo.dart';
// import 'package:project/widgets/google_button.dart';
// import 'package:project/widgets/footer_text_widget.dart';
// import 'package:project/routes/app_routes.dart';

// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({super.key});

//   @override
//   OnboardingScreenState createState() => OnboardingScreenState();
// }

// class OnboardingScreenState extends State<OnboardingScreen> {
//   final PageController _pageController = PageController();
//   int _currentPage = 0;
//   Timer? _timer; // Timer for auto-scrolling

//   final List<Map<String, String>> _onboardingData = [
//     {
//       "image": "assets/image1.jpg",
//       "title": "Connect with Professionals",
//       "description": "Build your network and explore career opportunities.",
//     },
//     {
//       "image": "assets/image2.jpg",
//       "title": "Stay Updated",
//       "description": "Follow industry trends and gain insights from experts.",
//     },
//     {
//       "image": "assets/image3.jpg",
//       "title": "Advance Your Career",
//       "description": "Showcase your skills and land your dream job.",
//     },
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _startAutoScroll();
//   }

//   void _startAutoScroll() {
//     _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
//       if (_currentPage < _onboardingData.length - 1) {
//         _currentPage++;
//       } else {
//         _currentPage = 0;
//       }
//       _pageController.animateToPage(
//         _currentPage,
//         duration: const Duration(milliseconds: 500),
//         curve: Curves.easeInOut,
//       );
//     });
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     _timer?.cancel();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Stack(
//         children: [
//           // LinkedIn logo at the top-left
//           const Positioned(top: 40, left: 20, child: LinkedInLogo()),
//           Column(
//             children: [
//               const SizedBox(height: 100), // Push onboarding content down
//               Expanded(
//                 child: PageView.builder(
//                   controller: _pageController,
//                   itemCount: _onboardingData.length,
//                   onPageChanged: (index) {
//                     setState(() {
//                       _currentPage = index;
//                     });
//                   },
//                   itemBuilder: (context, index) {
//                     final data = _onboardingData[index];
//                     return Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Image.asset(data["image"]!, width: 200),
//                         const SizedBox(height: 20),
//                         Text(
//                           data["title"]!,
//                           style: const TextStyle(
//                             fontSize: 24,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.black,
//                           ),
//                           textAlign: TextAlign.center,
//                         ),
//                         const SizedBox(height: 10),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 40),
//                           child: Text(
//                             data["description"]!,
//                             style: const TextStyle(
//                               fontSize: 16,
//                               color: Colors.black54,
//                             ),
//                             textAlign: TextAlign.center,
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//               ),

//               // Dots Indicator
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: List.generate(
//                   _onboardingData.length,
//                   (index) => GestureDetector(
//                     onTap: () {
//                       _pageController.animateToPage(
//                         index,
//                         duration: const Duration(milliseconds: 500),
//                         curve: Curves.easeInOut,
//                       );
//                     },
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 300),
//                       margin: const EdgeInsets.symmetric(horizontal: 5),
//                       width: _currentPage == index ? 12 : 8,
//                       height: 8,
//                       decoration: BoxDecoration(
//                         color: _currentPage == index ? Colors.black : Colors.grey,
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),

//               // Buttons Section
//               Padding(
//                 padding: const EdgeInsets.all(20.0),
//                 child: Column(
//                   children: [
//                     // Join Now Button
//                     SizedBox(
//                       width: double.infinity, // Make it stretch full width
//                       child: ElevatedButton(
//                         onPressed: () {
//                           // Navigate to the SignUp page
//                           Navigator.of(context).pushNamed(AppRoutes.signUp);
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: const Color(0xFF0077B5), // LinkedIn blue
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(25),
//                           ),
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                         ),
//                         child: const Text(
//                           "Join now",
//                           style: TextStyle(fontSize: 16, color: Colors.white),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 10),

//                     // Google Sign-in Button
//                     GoogleButton(
//                       onPressed: () {
//                         _showGoogleSignInDialog(context);
//                       },
//                     ),
//                     const SizedBox(height: 10),

//                     // Sign In Text Button
//                     FooterTextWidget(
//                       questionText: "Already have an account?",
//                       actionText: "Sign In",
//                       onTap: () {
//                         Navigator.pushNamed(context, AppRoutes.login);
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // Google Sign-In Confirmation Dialog
//   void _showGoogleSignInDialog(BuildContext context) {
//   showDialog(
//     context: context,
//     builder: (context) {
//       return AlertDialog(
//         title: const Text("Sign in with Google"),
//         content: const Text("LinkedIn wants to sign in with your Google account."),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop(); // Close dialog
//             },
//             child: const Text("Cancel", style: TextStyle(color: Colors.blue)),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop(); // Close dialog
//               Navigator.pushNamed(context, AppRoutes.chooseGoogleAccount); // ✅ Correct Navigation
//             },
//             child: const Text("Continue", style: TextStyle(color: Colors.blue)),
//           ),
//         ],
//       );
//     },
//   );
// }
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:project/widgets/linkedin_logo.dart';
import 'package:project/widgets/google_button.dart';
import 'package:project/widgets/footer_text_widget.dart';
import 'package:project/routes/app_routes.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  OnboardingScreenState createState() => OnboardingScreenState();
}

class OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer; // Timer for auto-scrolling

  final List<Map<String, String>> _onboardingData = [
    {
      "image": "assets/image1.jpg",
      "title": "Connect with Professionals",
      "description": "Build your network and explore career opportunities.",
    },
    {
      "image": "assets/image2.jpg",
      "title": "Stay Updated",
      "description": "Follow industry trends and gain insights from experts.",
    },
    {
      "image": "assets/image3.jpg",
      "title": "Advance Your Career",
      "description": "Showcase your skills and land your dream job.",
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentPage < _onboardingData.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // LinkedIn logo at the top-left
          const Positioned(top: 40, left: 20, child: LinkedInLogo()),
          Column(
            children: [
              const SizedBox(height: 100), // Push onboarding content down
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _onboardingData.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final data = _onboardingData[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(data["image"]!, width: 200),
                        const SizedBox(height: 20),
                        Text(
                          data["title"]!,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            data["description"]!,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Dots Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _onboardingData.length,
                  (index) => GestureDetector(
                    onTap: () {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: _currentPage == index ? 12 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == index ? Colors.black : Colors.grey,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),

              // Buttons Section
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // Join Now Button
                    SizedBox(
                      width: double.infinity, // Make it stretch full width
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to the SignUp page
                          Navigator.of(context).pushNamed(AppRoutes.signUp);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(
                            0xFF0077B5,
                          ), // LinkedIn blue
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          "Join now",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Google Sign-in Button
                    GoogleButton(
                      onPressed: () {
                        _showGoogleSignInDialog(context);
                      },
                    ),
                    const SizedBox(height: 10),

                    // Sign In Text Button
                    FooterTextWidget(
                      questionText: "Already have an account?",
                      actionText: "Sign In",
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.login);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Google Sign-In Confirmation Dialog
  void _showGoogleSignInDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Sign in with Google"),
          content: const Text(
            "LinkedIn wants to sign in with your Google account.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: const Text("Cancel", style: TextStyle(color: Colors.blue)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.pushNamed(
                  context,
                  AppRoutes.chooseGoogleAccount,
                ); // ✅ Correct Navigation
              },
              child: const Text(
                "Continue",
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        );
      },
    );
  }
}

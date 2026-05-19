// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:project/features/auth/domain/auth_provider.dart';
// import 'package:project/routes/app_routes.dart';
// import 'package:vibration/vibration.dart';
// import 'package:flutter/services.dart';
// import 'dart:developer' as dev;

// // OTP Provider
// final otpProvider = StateProvider<String>((ref) => "");
// final timerProvider = StateProvider<int>((ref) => 30); // Countdown Timer

// class VerifyEmailPage extends ConsumerStatefulWidget {
//   final String email; // User email
//   final String correctOtp; // Correct OTP sent from SignUpPage
//   final String? password; // User password for registration
//   final String? username; // User's full name for registration

//   const VerifyEmailPage({
//     super.key,
//     required this.email,
//     required this.correctOtp,
//     this.password,
//     this.username,
//   });

//   @override
//   _VerifyEmailPageState createState() => _VerifyEmailPageState();
// }

// class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage> {
//   late TextEditingController _otpController;
//   late FocusNode _focusNode;
//   bool _isRegistering = false;
//   String _currentOtp = "";
//   bool _isValidOtp = true;

//   @override
//   void initState() {
//     super.initState();
//     _otpController = TextEditingController();
//     _focusNode = FocusNode();
//     startTimer();

//     // Store the current OTP
//     _currentOtp = widget.correctOtp;

//     // Determine if this is a registration flow (both password and username are provided)
//     _isRegistering = widget.password != null && widget.username != null;

//     dev.log("📱 VerifyEmailPage initialized for ${widget.email}", name: "Auth Debug");
//     dev.log("🔑 Expecting OTP: $_currentOtp", name: "Auth Debug");

//     // Auto-focus on OTP field when page loads
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _focusNode.requestFocus();
//     });
//   }

//   @override
//   void dispose() {
//     _otpController.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }

//   void startTimer() {
//     ref.read(timerProvider.notifier).state = 30; // Reset Timer
//     Future.doWhile(() async {
//       await Future.delayed(const Duration(seconds: 1));
//       if (ref.read(timerProvider) > 0) {
//         ref.read(timerProvider.notifier).state--;
//         return true;
//       }
//       return false;
//     });
//   }

//   Future<void> validateOTP(BuildContext context) async {
//     final enteredOtp = _otpController.text;

//     dev.log("🔄 Validating OTP: $enteredOtp against $_currentOtp", name: "Auth Debug");

//     // Validate input contains only digits
//     if (!RegExp(r'^[0-9]+$').hasMatch(enteredOtp)) {
//       setState(() => _isValidOtp = false);
//       if (await Vibration.hasVibrator() ?? false) {
//         Vibration.vibrate(duration: 200);
//       }
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("OTP must contain only numbers")),
//       );
//       return;
//     }

//     if (enteredOtp == _currentOtp) {
//       setState(() => _isValidOtp = true);
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (BuildContext context) {
//           return const Center(
//             child: CircularProgressIndicator(),
//           );
//         },
//       );

//       try {
//         // Verify email which will set isVerified=true and isLoggedIn=true
//         bool verified = await ref.read(authProvider.notifier).verifyEmail(widget.email, _currentOtp);

//         if (verified) {
//           dev.log("✅ OTP verified successfully for: ${widget.email}", name: "Auth Debug");
//           ref.invalidate(authProvider);

//           // Wait for state to update
//           await Future.delayed(const Duration(milliseconds: 500));

//           Navigator.pop(context); // Dismiss loading dialog

//           // Navigate to home page
//           Navigator.pushNamedAndRemoveUntil(
//             context,
//             AppRoutes.newsFeed,
//             (route) => false
//           );

//           String message = _isRegistering
//               ? "Welcome! Your account has been created successfully."
//               : "Email verified. Welcome back!";

//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(message))
//           );
//         } else {
//           Navigator.pop(context); // Dismiss loading dialog
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("An error occurred during verification. Please try again."))
//           );
//         }
//       } catch (e) {
//         Navigator.pop(context); // Dismiss loading dialog
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Error: ${e.toString()}")),
//         );
//       }
//     } else {
//       setState(() => _isValidOtp = false);
//       if (await Vibration.hasVibrator() ?? false) {
//         Vibration.vibrate(duration: 200);
//       }
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Invalid OTP. Please try again.")),
//       );
//     }
//   }

//   Future<void> resendOTP() async {
//     try {
//       // Generate and send new OTP
//       String newOtp = await ref.read(authProvider.notifier).resendVerificationOtp(widget.email);

//       // Update the current OTP
//       setState(() {
//         _currentOtp = newOtp;
//         _isValidOtp = true;
//       });

//       // Reset timer
//       startTimer();

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("OTP resent to your email")),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Failed to resend OTP: ${e.toString()}")),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final timer = ref.watch(timerProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(""),
//         backgroundColor: Colors.white,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // LinkedIn Logo
//             Row(
//               children: [
//                 Text("Linked", style: GoogleFonts.roboto(fontSize: 32, fontWeight: FontWeight.bold)),
//                 Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(4)),
//                   child: Text("in", style: GoogleFonts.roboto(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 20),

//             // Title
//             Text(
//               "Enter the verification code",
//               style: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.bold),
//             ),

//             const SizedBox(height: 10),

//             // Description
//             RichText(
//               text: TextSpan(
//                 text: "We sent the verification code to ",
//                 style: GoogleFonts.roboto(fontSize: 16, color: Colors.black),
//                 children: [
//                   TextSpan(text: widget.email, style: const TextStyle(fontWeight: FontWeight.bold)),
//                   const TextSpan(text: "  "),
//                   TextSpan(text: "Edit email", style: GoogleFonts.roboto(fontSize: 16, color: Colors.blue)),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 20),

//             // OTP Input
//             Text("6 digit code*", style: GoogleFonts.roboto(fontSize: 16)),

//             const SizedBox(height: 10),

//             TextField(
//               controller: _otpController,
//               focusNode: _focusNode,
//               keyboardType: TextInputType.number,
//               maxLength: 6,
//               textAlign: TextAlign.center,
//               style: GoogleFonts.roboto(
//                 fontSize: 22,
//                 fontWeight: FontWeight.bold,
//                 letterSpacing: 10,
//                 color: _isValidOtp ? Colors.black : Colors.red,
//               ),
//               decoration: InputDecoration(
//                 counterText: "",
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                   borderSide: BorderSide(
//                     color: _isValidOtp ? Colors.grey : Colors.red,
//                     width: 2.0,
//                   ),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                   borderSide: BorderSide(
//                     color: _isValidOtp ? Colors.blue : Colors.red,
//                     width: 2.0,
//                   ),
//                 ),
//               ),
//               onChanged: (value) {
//                 setState(() {
//                   if (!_isValidOtp && value.length == 6) {
//                     _isValidOtp = true;
//                   }
//                 });
//               },
//               inputFormatters: [
//                 FilteringTextInputFormatter.digitsOnly,
//               ],
//             ),

//             const SizedBox(height: 20),

//             // Resend Code Button & Timer
//             if (timer > 0)
//               Text("✔ Code sent. You can try sending again in ${timer}s...",
//                   style: GoogleFonts.roboto(fontSize: 14, color: Colors.green))
//             else
//               GestureDetector(
//                 onTap: resendOTP,
//                 child: Text("Resend code",
//                     style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
//               ),

//             const Spacer(),

//             // Registration message for clarity
//             if (_isRegistering)
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 16),
//                 child: Text(
//                   "Once verified, your account will be created and you'll be logged in automatically.",
//                   style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey[700]),
//                   textAlign: TextAlign.center,
//                 ),
//               ),

//             // Next Button
//             ElevatedButton(
//               onPressed: _otpController.text.length == 6 ? () => validateOTP(context) : null,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: _otpController.text.length == 6 ? Colors.blue : Colors.grey[300],
//                 foregroundColor: Colors.white,
//                 minimumSize: const Size(double.infinity, 50),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//               ),
//               child: const Text("Verify"),
//             ),

//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }
// }

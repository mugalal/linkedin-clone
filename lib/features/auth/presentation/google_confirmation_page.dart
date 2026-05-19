import 'package:flutter/material.dart';
import 'package:project/routes/app_routes.dart';

class GoogleConfirmationPage extends StatelessWidget {
  const GoogleConfirmationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign in with Google'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset('assets/Google-icon.png', width: 28, height: 28),
                const SizedBox(width: 12),
                const Text(
                  'Continue to LinkedIn Clone',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Google will share your basic profile information with the app. You can continue with an existing Google account or choose another account on the next screen.',
              style: TextStyle(fontSize: 16, height: 1.4),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed:
                      () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.chooseGoogleAccount,
                      ),
                  child: const Text('Continue'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:project/features/auth/domain/auth_provider.dart';
// import 'package:project/routes/app_routes.dart';
// import 'package:project/core/utils/json_storage.dart';
// import 'package:google_sign_in/google_sign_in.dart';

// class GoogleConfirmationPage extends ConsumerStatefulWidget {
//   const GoogleConfirmationPage({super.key});

//   @override
//   ConsumerState<GoogleConfirmationPage> createState() =>
//       _GoogleConfirmationPageState();
// }

// class _GoogleConfirmationPageState
//     extends ConsumerState<GoogleConfirmationPage> {
//   String? selectedEmail;
//   List<String> storedEmails = [];
//   final TextEditingController _newEmailController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _loadStoredEmails();
//   }

//   Future<void> _loadStoredEmails() async {
//     // Load users from storage and extract Google emails
//     final users = await JSONStorage.loadUsers();
//     final googleEmails =
//         users
//             .where((user) => user['password'] == 'googleAuth')
//             .map<String>((user) => user['email'] as String)
//             .toList();

//     setState(() {
//       storedEmails = googleEmails;
//       if (googleEmails.isNotEmpty) {
//         selectedEmail = googleEmails.first;
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _newEmailController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get all registered users from local storage
//     final authState = ref.watch(authProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           "accounts.google.com",
//           style: TextStyle(fontSize: 16),
//         ),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.close),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(height: 20),
//             Container(
//               padding: const EdgeInsets.symmetric(vertical: 12),
//               decoration: const BoxDecoration(
//                 border: Border(
//                   bottom: BorderSide(color: Colors.grey, width: 0.5),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Image.asset('assets/Google-icon.png', width: 24, height: 24),
//                   const SizedBox(width: 12),
//                   const Text(
//                     "Sign in with Google",
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 40),
//             const Text(
//               "Sign in to LinkedIn",
//               style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 20),
//             const Text(
//               "By continuing, Google will share your name, email address, language preference and profile picture with LinkedIn. See LinkedIn's privacy policy and Terms of Service.",
//               style: TextStyle(fontSize: 16),
//             ),
//             const SizedBox(height: 30),

//             // Dropdown to select a stored Google email
//             if (storedEmails.isNotEmpty)
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade300),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: DropdownButton<String>(
//                   isExpanded: true,
//                   value: selectedEmail,
//                   hint: const Text("Select Google Account"),
//                   items:
//                       storedEmails.map((email) {
//                         return DropdownMenuItem<String>(
//                           value: email,
//                           child: Text(
//                             email,
//                             style: const TextStyle(fontSize: 16),
//                           ),
//                         );
//                       }).toList(),
//                   onChanged: (email) => setState(() => selectedEmail = email),
//                 ),
//               ),

//             if (storedEmails.isNotEmpty) const SizedBox(height: 15),

//             // "Use Another Account" button
//             TextButton(
//               onPressed: () => _showAddAccountDialog(context),
//               child: const Text(
//                 "Use Another Account",
//                 style: TextStyle(
//                   fontSize: 16,
//                   color: Colors.blue,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),

//             const SizedBox(height: 20),
//             const Text(
//               "You can manage Sign in with Google in your Google Account.",
//               style: TextStyle(fontSize: 14),
//             ),
//             const Spacer(),

//             // Loading indicator when auth is in progress
//             if (authState.isLoading)
//               const Center(child: CircularProgressIndicator()),

//             // Error message
//             if (authState.error != null)
//               Text(
//                 authState.error!,
//                 style: const TextStyle(color: Colors.red, fontSize: 14),
//               ),

//             // Continue Button
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text("Cancel", style: TextStyle(fontSize: 16)),
//                 ),
//                 ElevatedButton(
//                   onPressed:
//                       selectedEmail != null && !authState.isLoading
//                           ? () => _handleGoogleLogin(context, selectedEmail!)
//                           : null, // Disable if no account is selected or loading
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue,
//                     foregroundColor: Colors.white,
//                   ),
//                   child: const Text("Continue", style: TextStyle(fontSize: 16)),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
//             Row(
//               children: const [
//                 Text("English (United Kingdom)"),
//                 Icon(Icons.arrow_drop_down),
//               ],
//             ),
//             const SizedBox(height: 20),
//             Row(
//               children: const [
//                 Text("Help", style: TextStyle(color: Colors.grey)),
//                 SizedBox(width: 32),
//                 Text("Privacy", style: TextStyle(color: Colors.grey)),
//                 SizedBox(width: 32),
//                 Text("Terms", style: TextStyle(color: Colors.grey)),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Function to handle Google login
//   void _handleGoogleLogin(BuildContext context, String email) async {
//     // First try to authenticate with Google
//     final authNotifier = ref.read(authProvider.notifier);
// // Use the same _googleSignIn instance as above so Android requests an ID token
// final googleUser = await GoogleSignIn(
//   scopes: ['email', 'profile'],
//   serverClientId: '29238721488-6g2nt68be0bk4hnp2hdv0fp6rfcu7c71.apps.googleusercontent.com',
// ).signIn();

//     final googleAuth = await googleUser?.authentication;
//     final idToken = googleAuth?.idToken;

//     await authNotifier.socialLogin(idToken!);

//     if (!ref.read(authProvider).isAuthenticated) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Google login failed')));
//       return;
//     }

//     // Update the stored user as logged in
//     await _updateUserLoginStatus(email);

//     // Navigate to processing screen
//     Navigator.pushNamedAndRemoveUntil(
//       context,
//       AppRoutes.googleAuthProcessing,
//       (route) => false, // Clears all previous pages
//     );
//   }

//   // Update a user's login status
//   Future<void> _updateUserLoginStatus(String email) async {
//     final users = await JSONStorage.loadUsers();

//     final userIndex = users.indexWhere((user) => user['email'] == email);

//     if (userIndex != -1) {
//       // Existing user → Mark as logged in
//       users[userIndex]['isLoggedIn'] = true;
//     } else {
//       // New Google user → Register and log in
//       users.add({
//         'email': email,
//         'password': 'googleAuth',
//         'username': email.split('@')[0],
//         'isVerified': true,
//         'isLoggedIn': true,
//       });
//     }

//     // Save updated users list
//     await JSONStorage.saveUsers(users);
//   }

//   // Function to show "Add New Account" dialog
//  void _showAddAccountDialog(BuildContext context) {
//   showDialog(
//     context: context,
//     builder: (context) => AlertDialog(
//       title: const Text("Add Google Account"),
//       content: TextField(
//         controller: _newEmailController,
//         decoration: const InputDecoration(
//           hintText: "Enter your Google email",
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text("Cancel"),
//         ),
//         TextButton(
//           onPressed: () {
//             final newEmail = _newEmailController.text.trim();
//             if (newEmail.isNotEmpty) {
//               // Just add to the in-memory list without saving to local storage
//               setState(() {
//                 storedEmails.add(newEmail);
//                 selectedEmail = newEmail;
//               });
//               Navigator.pop(context);

//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text('New Google account added: $newEmail'),
//                 ),
//               );
//             }
//           },
//           child: const Text("Add"),
//         ),
//       ],
//     ),
//   );
// }
// }

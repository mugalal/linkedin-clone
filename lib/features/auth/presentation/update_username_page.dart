import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/auth/domain/auth_provider.dart';

class UpdateUsernameScreen extends ConsumerStatefulWidget {
  final String currentUsername;
  final String email;

  const UpdateUsernameScreen({
    super.key,
    required this.currentUsername,
    required this.email,
  });

  @override
  _UpdateUsernameScreenState createState() => _UpdateUsernameScreenState();
}

class _UpdateUsernameScreenState extends ConsumerState<UpdateUsernameScreen> {
  late TextEditingController _usernameController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.currentUsername);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _updateUsername() async {
    if (_usernameController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Username cannot be empty")));
      return;
    }

    // Check if the username is unchanged
    final currentUser = ref.read(userProvider);
    if (currentUser == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Not logged in")));
      return;
    }

    if (_usernameController.text.trim() == currentUser.userName) {
      Navigator.pop(context);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authNotifier = ref.read(authProvider.notifier);
      await authNotifier.updateUsername(_usernameController.text.trim());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Username updated successfully!")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error updating username: ${e.toString()}")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // LinkedIn color scheme
    final linkedInBlue = Color(0xFF0077B5);
    final linkedInLightGray = Color(0xFFF3F6F8);
    final linkedInDarkGray = Color(0xFF666666);
    final linkedInBorderGray = Color(0xFFE0E0E0);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Update Username",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: linkedInBlue,
        elevation: 0,
      ),
      body: Container(
        color: linkedInLightGray,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.0),
                  border: Border.all(color: linkedInBorderGray),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Enter a new username",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: linkedInDarkGray,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        hintText: "New username",
                        hintStyle: TextStyle(
                          color: linkedInDarkGray.withOpacity(0.7),
                        ),
                        border: OutlineInputBorder(
                          borderSide: BorderSide(color: linkedInBorderGray),
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: linkedInBorderGray),
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: linkedInBlue),
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _updateUsername,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: linkedInBlue,
                          disabledBackgroundColor: linkedInBlue.withOpacity(
                            0.7,
                          ),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                        child:
                            _isLoading
                                ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : const Text(
                                  "Update Username",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                      ),
                    ),
                  ],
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
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:project/features/auth/domain/auth_provider.dart';

// class UpdateUsernameScreen extends ConsumerStatefulWidget {
//   final String currentUsername;
//   final String email;

//   const UpdateUsernameScreen({
//     super.key,
//     required this.currentUsername,
//     required this.email,
//   });

//   @override
//   _UpdateUsernameScreenState createState() => _UpdateUsernameScreenState();
// }

// class _UpdateUsernameScreenState extends ConsumerState<UpdateUsernameScreen> {
//   late TextEditingController _usernameController;
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     _usernameController = TextEditingController(text: widget.currentUsername);
//   }

//   @override
//   void dispose() {
//     _usernameController.dispose();
//     super.dispose();
//   }

//   Future<void> _updateUsername() async {
//     if (_usernameController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Username cannot be empty")),
//       );
//       return;
//     }

//     final auth = ref.read(authProvider);
//     final loggedInUser = auth.firstWhere(
//       (user) => user.isLoggedIn,
//       orElse: () => User(
//         userId: '',
//         email: widget.email,
//         username: widget.currentUsername,
//         password: "", // Fix: Provide default password
//         isVerified: true,
//         isLoggedIn: true,
//       ),
//     );

//     if (_usernameController.text.trim() == loggedInUser.username) {
//       Navigator.pop(context);
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       final authNotifier = ref.read(authProvider.notifier);
//       await authNotifier.updateUsername(
//         _usernameController.text.trim());

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Username updated successfully!")),
//         );
//         ref.refresh(authProvider); // Fix: Ensure the updated username reflects in the UI
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Error updating username: ${e.toString()}")),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // LinkedIn color scheme
//     final linkedInBlue = Color(0xFF0077B5);
//     final linkedInLightGray = Color(0xFFF3F6F8);
//     final linkedInDarkGray = Color(0xFF666666);
//     final linkedInBorderGray = Color(0xFFE0E0E0);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           "Update Username",
//           style: TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.w600,
//             fontSize: 18,
//           ),
//         ),
//         backgroundColor: linkedInBlue,
//         elevation: 0,
//       ),
//       body: Container(
//         color: linkedInLightGray,
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(20.0),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(4.0),
//                   border: Border.all(color: linkedInBorderGray),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       "Enter a new username",
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w500,
//                         color: linkedInDarkGray,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     TextField(
//                       controller: _usernameController,
//                       decoration: InputDecoration(
//                         hintText: "New username",
//                         hintStyle: TextStyle(color: linkedInDarkGray.withOpacity(0.7)),
//                         border: OutlineInputBorder(
//                           borderSide: BorderSide(color: linkedInBorderGray),
//                           borderRadius: BorderRadius.circular(4.0),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderSide: BorderSide(color: linkedInBorderGray),
//                           borderRadius: BorderRadius.circular(4.0),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderSide: BorderSide(color: linkedInBlue),
//                           borderRadius: BorderRadius.circular(4.0),
//                         ),
//                         filled: true,
//                         fillColor: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: _isLoading ? null : _updateUsername,
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           backgroundColor: linkedInBlue,
//                           disabledBackgroundColor: linkedInBlue.withOpacity(0.7),
//                           foregroundColor: Colors.white,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(24),
//                           ),
//                           elevation: 0,
//                         ),
//                         child: _isLoading
//                             ? SizedBox(
//                                 height: 20,
//                                 width: 20,
//                                 child: CircularProgressIndicator(
//                                   strokeWidth: 2,
//                                   valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                                 ),
//                               )
//                             : const Text(
//                                 "Update Username",
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

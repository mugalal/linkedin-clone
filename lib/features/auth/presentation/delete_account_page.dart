import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/routes/app_routes.dart';
import 'dart:developer' as dev;

class DeleteAccountScreen extends ConsumerStatefulWidget {
  final String email;

  const DeleteAccountScreen({super.key, required this.email});

  @override
  _DeleteAccountScreenState createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _showPassword = false;
  bool _confirmDelete = false;

  Future<void> _deleteAccount() async {
    if (_passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your password to confirm")),
      );
      return;
    }

    if (!_confirmDelete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please check the confirmation box")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authState = ref.read(authProvider);
      final currentUser = authState.user;

      if (currentUser == null || !authState.isAuthenticated) {
        throw Exception("No logged-in user found");
      }

      // 🔍 Debug Logs
      dev.log(
        "🔵 Current user email: ${currentUser.email}",
        name: "Auth Debug",
      );
      dev.log(
        "🔵 Entered password: '${_passwordController.text}'",
        name: "Auth Debug",
      );

      // 🔥 Call `deleteAccount()` with entered password
      final auth = ref.read(authProvider.notifier);
      await auth.deleteAccount(_passwordController.text);

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Delete Account"),
        backgroundColor: const Color(0xFF0077B5),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                "Delete Account",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D2226),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Color(0xFFE0E0E0)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.red,
                          size: 24,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Warning: Account Deletion",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1D2226),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "This action will permanently delete your account and all associated data. This action cannot be undone.",
                      style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Please enter your password to confirm:",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1D2226),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: !_showPassword,
                decoration: InputDecoration(
                  hintText: "Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                      color: const Color(0xFF0077B5),
                    ),
                    onPressed: () {
                      setState(() {
                        _showPassword = !_showPassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _confirmDelete,
                    onChanged: (value) {
                      setState(() {
                        _confirmDelete = value ?? false;
                      });
                    },
                    activeColor: const Color(0xFF0077B5),
                  ),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        "I understand that this action is permanent and cannot be undone",
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF666666),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _deleteAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    disabledBackgroundColor: const Color(0xFFCCCCCC),
                  ),
                  child:
                      _isLoading
                          ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : const Text(
                            "Delete My Account",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: const BorderSide(color: Color(0xFF0077B5)),
                    ),
                  ),
                  child: const Text(
                    "Cancel",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0077B5),
                    ),
                  ),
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
// import 'package:project/routes/app_routes.dart';
// import 'dart:developer' as dev;

// class DeleteAccountScreen extends ConsumerStatefulWidget {
//   final String email;

//   const DeleteAccountScreen({
//     super.key,
//     required this.email,
//   });

//   @override
//   _DeleteAccountScreenState createState() => _DeleteAccountScreenState();
// }

// class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
//   final TextEditingController _passwordController = TextEditingController();
//   bool _isLoading = false;
//   bool _showPassword = false;
//   bool _confirmDelete = false;

//   Future<void> _deleteAccount() async {
//     if (_passwordController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please enter your password to confirm")),
//       );
//       return;
//     }

//     if (!_confirmDelete) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please check the confirmation box")),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       // 🔥 Get currently logged-in user
//       final users = ref.read(authProvider);
//       final currentUser = users.firstWhere(
//         (user) => user.isLoggedIn,
//         orElse: () => throw Exception("No logged-in user found"),
//       );

//       // 🔍 Debug Logs
//       dev.log("🔵 Current user email: ${currentUser.email}", name: "Auth Debug");
//       dev.log("🔵 Entered password: '${_passwordController.text}'", name: "Auth Debug");

//       // 🔥 Call `deleteAccount()` with entered password
//       final auth = ref.read(authProvider.notifier);
//       await auth.deleteAccount(_passwordController.text);

//       if (mounted) {
//         Navigator.pushNamedAndRemoveUntil(
//           context,
//           AppRoutes.login,
//           (route) => false,
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _passwordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Delete Account"),
//         backgroundColor: const Color(0xFF0077B5),
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const SizedBox(height: 16),
//               const Text(
//                 "Delete Account",
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF1D2226),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: const Color(0xFFE0E0E0)),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         const Icon(
//                           Icons.warning_amber_rounded,
//                           color: Colors.red,
//                           size: 24,
//                         ),
//                         const SizedBox(width: 8),
//                         const Text(
//                           "Warning: Account Deletion",
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                             color: Color(0xFF1D2226),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     const Text(
//                       "This action will permanently delete your account and all associated data. This action cannot be undone.",
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: Color(0xFF666666),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 24),
//               const Text(
//                 "Please enter your password to confirm:",
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w500,
//                   color: Color(0xFF1D2226),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               TextField(
//                 controller: _passwordController,
//                 obscureText: !_showPassword,
//                 decoration: InputDecoration(
//                   hintText: "Password",
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(4),
//                     borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
//                   ),
//                   filled: true,
//                   fillColor: Colors.white,
//                   suffixIcon: IconButton(
//                     icon: Icon(
//                       _showPassword ? Icons.visibility_off : Icons.visibility,
//                       color: const Color(0xFF0077B5),
//                     ),
//                     onPressed: () {
//                       setState(() {
//                         _showPassword = !_showPassword;
//                       });
//                     },
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Checkbox(
//                     value: _confirmDelete,
//                     onChanged: (value) {
//                       setState(() {
//                         _confirmDelete = value ?? false;
//                       });
//                     },
//                     activeColor: const Color(0xFF0077B5),
//                   ),
//                   const Expanded(
//                     child: Padding(
//                       padding: EdgeInsets.only(top: 4),
//                       child: Text(
//                         "I understand that this action is permanent and cannot be undone",
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Color(0xFF666666),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 32),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isLoading ? null : _deleteAccount,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(24),
//                     ),
//                     disabledBackgroundColor: const Color(0xFFCCCCCC),
//                   ),
//                   child: _isLoading
//                       ? const SizedBox(
//                           height: 20,
//                           width: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         )
//                       : const Text(
//                           "Delete My Account",
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               SizedBox(
//                 width: double.infinity,
//                 child: TextButton(
//                   onPressed: () {
//                     Navigator.pop(context);
//                   },
//                   style: TextButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(24),
//                       side: const BorderSide(color: Color(0xFF0077B5)),
//                     ),
//                   ),
//                   child: const Text(
//                     "Cancel",
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: Color(0xFF0077B5),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

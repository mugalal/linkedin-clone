import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/core/utils/validators.dart';
import 'package:project/features/auth/domain/auth_provider.dart';

class UpdatePasswordScreen extends ConsumerStatefulWidget {
  final String email;

  const UpdatePasswordScreen({super.key, required this.email});

  @override
  _UpdatePasswordScreenState createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends ConsumerState<UpdatePasswordScreen> {
  final _formKey = GlobalKey<FormState>(); // Form key for validation

  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isLoading = false;
  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  // Replace the _updatePassword method in UpdatePasswordScreen with this:
  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) {
      return; // Stop if validation fails
    }

    setState(() => _isLoading = true);

    try {
      final authNotifier = ref.read(authProvider.notifier);

      // Call the appropriate method in the auth provider
      await authNotifier.updatePassword(
        currentPassword: _currentPasswordController.text.trim(),
        newPassword: _newPasswordController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Password updated successfully!")),
        );
        Navigator.pop(context);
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
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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
          "Update Password",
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
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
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
                          "Step 1: Verify your current password",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _currentPasswordController,
                          obscureText: !_showCurrentPassword,
                          decoration: InputDecoration(
                            hintText: "Current password",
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
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showCurrentPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: linkedInDarkGray,
                              ),
                              onPressed: () {
                                setState(
                                  () =>
                                      _showCurrentPassword =
                                          !_showCurrentPassword,
                                );
                              },
                            ),
                          ),
                          validator:
                              (value) =>
                                  value == null || value.isEmpty
                                      ? "Current password cannot be empty"
                                      : null,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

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
                          "Step 2: Create a new password",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _newPasswordController,
                          obscureText: !_showNewPassword,
                          decoration: InputDecoration(
                            hintText: "New password",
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
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showNewPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: linkedInDarkGray,
                              ),
                              onPressed: () {
                                setState(
                                  () => _showNewPassword = !_showNewPassword,
                                );
                              },
                            ),
                          ),
                          validator: Validators.validatePassword,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: !_showConfirmPassword,
                          decoration: InputDecoration(
                            hintText: "Confirm new password",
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
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showConfirmPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: linkedInDarkGray,
                              ),
                              onPressed: () {
                                setState(
                                  () =>
                                      _showConfirmPassword =
                                          !_showConfirmPassword,
                                );
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Confirm password cannot be empty';
                            }
                            if (value != _newPasswordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _updatePassword,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: linkedInBlue,
                        disabledBackgroundColor: linkedInBlue.withOpacity(0.7),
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
                                "Update Password",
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
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:project/features/auth/domain/auth_provider.dart';
// import 'package:project/core/utils/validators.dart';

// class UpdatePasswordScreen extends ConsumerStatefulWidget {
//   final String email;

//   const UpdatePasswordScreen({
//     super.key,
//     required this.email,
//   });

//   @override
//   _UpdatePasswordScreenState createState() => _UpdatePasswordScreenState();
// }

// class _UpdatePasswordScreenState extends ConsumerState<UpdatePasswordScreen> {
//   final _formKey = GlobalKey<FormState>(); // Form key for validation

//   final TextEditingController _currentPasswordController = TextEditingController();
//   final TextEditingController _newPasswordController = TextEditingController();
//   final TextEditingController _confirmPasswordController = TextEditingController();

//   bool _isLoading = false;
//   bool _showCurrentPassword = false;
//   bool _showNewPassword = false;
//   bool _showConfirmPassword = false;

//   Future<void> _updatePassword() async {
//     if (!_formKey.currentState!.validate()) {
//       return; // Stop if validation fails
//     }

//     setState(() => _isLoading = true);

//     try {
//       final users = ref.read(authProvider);
//       final currentUser = users.firstWhere(
//         (user) => user.email == widget.email,
//         orElse: () => throw Exception("User not found"),
//       );

//       if (currentUser.password != _currentPasswordController.text) {
//         throw Exception("Current password is incorrect");
//       }

//       // Update Password
//       final auth = ref.read(authProvider.notifier);
//       await auth.updatePassword(widget.email, _newPasswordController.text.trim());

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Password updated successfully!")),
//         );
//         Navigator.pop(context);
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
//     _currentPasswordController.dispose();
//     _newPasswordController.dispose();
//     _confirmPasswordController.dispose();
//     super.dispose();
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
//           "Update Password",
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
//           child: Form(
//             key: _formKey,
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(20.0),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(4.0),
//                       border: Border.all(color: linkedInBorderGray),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "Step 1: Verify your current password",
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         TextFormField(
//                           controller: _currentPasswordController,
//                           obscureText: !_showCurrentPassword,
//                           decoration: InputDecoration(
//                             hintText: "Current password",
//                             hintStyle: TextStyle(color: linkedInDarkGray.withOpacity(0.7)),
//                             border: OutlineInputBorder(
//                               borderSide: BorderSide(color: linkedInBorderGray),
//                               borderRadius: BorderRadius.circular(4.0),
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: linkedInBorderGray),
//                               borderRadius: BorderRadius.circular(4.0),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: linkedInBlue),
//                               borderRadius: BorderRadius.circular(4.0),
//                             ),
//                             filled: true,
//                             fillColor: Colors.white,
//                             suffixIcon: IconButton(
//                               icon: Icon(
//                                 _showCurrentPassword ? Icons.visibility_off : Icons.visibility,
//                                 color: linkedInDarkGray,
//                               ),
//                               onPressed: () {
//                                 setState(() => _showCurrentPassword = !_showCurrentPassword);
//                               },
//                             ),
//                           ),
//                           validator: (value) => value == null || value.isEmpty
//                               ? "Current password cannot be empty"
//                               : null,
//                         ),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 16),

//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(20.0),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(4.0),
//                       border: Border.all(color: linkedInBorderGray),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "Step 2: Create a new password",
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         TextFormField(
//                           controller: _newPasswordController,
//                           obscureText: !_showNewPassword,
//                           decoration: InputDecoration(
//                             hintText: "New password",
//                             hintStyle: TextStyle(color: linkedInDarkGray.withOpacity(0.7)),
//                             border: OutlineInputBorder(
//                               borderSide: BorderSide(color: linkedInBorderGray),
//                               borderRadius: BorderRadius.circular(4.0),
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: linkedInBorderGray),
//                               borderRadius: BorderRadius.circular(4.0),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: linkedInBlue),
//                               borderRadius: BorderRadius.circular(4.0),
//                             ),
//                             filled: true,
//                             fillColor: Colors.white,
//                             suffixIcon: IconButton(
//                               icon: Icon(
//                                 _showNewPassword ? Icons.visibility_off : Icons.visibility,
//                                 color: linkedInDarkGray,
//                               ),
//                               onPressed: () {
//                                 setState(() => _showNewPassword = !_showNewPassword);
//                               },
//                             ),
//                           ),
//                           validator: Validators.validatePassword,
//                         ),
//                         const SizedBox(height: 16),
//                         TextFormField(
//                           controller: _confirmPasswordController,
//                           obscureText: !_showConfirmPassword,
//                           decoration: InputDecoration(
//                             hintText: "Confirm new password",
//                             hintStyle: TextStyle(color: linkedInDarkGray.withOpacity(0.7)),
//                             border: OutlineInputBorder(
//                               borderSide: BorderSide(color: linkedInBorderGray),
//                               borderRadius: BorderRadius.circular(4.0),
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: linkedInBorderGray),
//                               borderRadius: BorderRadius.circular(4.0),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderSide: BorderSide(color: linkedInBlue),
//                               borderRadius: BorderRadius.circular(4.0),
//                             ),
//                             filled: true,
//                             fillColor: Colors.white,
//                             suffixIcon: IconButton(
//                               icon: Icon(
//                                 _showConfirmPassword ? Icons.visibility_off : Icons.visibility,
//                                 color: linkedInDarkGray,
//                               ),
//                               onPressed: () {
//                                 setState(() => _showConfirmPassword = !_showConfirmPassword);
//                               },
//                             ),
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Confirm password cannot be empty';
//                             }
//                             if (value != _newPasswordController.text) {
//                               return 'Passwords do not match';
//                             }
//                             return null;
//                           },
//                         ),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 24),

//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: _isLoading ? null : _updatePassword,
//                       style: ElevatedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         backgroundColor: linkedInBlue,
//                         disabledBackgroundColor: linkedInBlue.withOpacity(0.7),
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(24),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: _isLoading
//                           ? SizedBox(
//                               height: 20,
//                               width: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                               ),
//                             )
//                           : const Text(
//                               "Update Password",
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

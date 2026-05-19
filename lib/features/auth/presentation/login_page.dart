import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/core/services/websocket/web_socket_service.dart';
import 'package:project/widgets/google_button.dart';
import 'package:project/widgets/or_divider.dart';
import 'package:project/widgets/email_input_field.dart';
import 'package:project/widgets/password_input_widget.dart';
import 'package:project/routes/app_routes.dart';
import 'package:project/widgets/linkedin_logo.dart';
import 'package:project/features/auth/domain/auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  bool remember = false;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      try {
        print('start validation');
        await ref.read(authProvider.notifier).login(email, password);
        print('User logged in successfully');
        // final currentUser = ref.read(authProvider.notifier).user;
        // final userId = currentUser?.userId;
        // print("token ${currentUser?.resetToken}");
        // WebSocketService.instance.connect(userId!);
        // print("User ID: $userId");
        print("token ${UserSessionService().token}");
        // After login finishes successfully, check if user is authenticated
        final isAuthenticated = ref.read(authProvider).isAuthenticated;

        if (isAuthenticated) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        } else {
          // ❌ Show error message if login failed
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invalid email or password')),
          );
        }
      } catch (e) {
        // If login request itself throws
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: ${e.toString()}')),
        );
      }
    }
  }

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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // LinkedIn Logo
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: const LinkedInLogo(),
              ),

              // Sign-in form
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sign-in title
                      Text(
                        "Sign in",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Email input field
                      EmailInputField(controller: _emailController),

                      const SizedBox(height: 20),

                      // Password input field
                      PasswordInputField(controller: _passwordController),

                      const SizedBox(height: 20),

                      // Remember me checkbox and "Learn more" text
                      Row(
                        children: [
                          Checkbox(
                            value: remember,
                            activeColor: Colors.green[900],
                            onChanged: (value) {
                              setState(() {
                                remember = value ?? false;
                              });
                            },
                          ),
                          Text(
                            "Remember me.",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Learn more",
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Forget password text
                      GestureDetector(
                        onTap: () {
                          Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.forgotPassword);
                        },
                        child: Text(
                          "Forget Password?",
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Continue button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25.0),
                              side: BorderSide(color: Colors.blue),
                            ),
                          ),
                          onPressed: _handleLogin,
                          child: Text(
                            "Continue",
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // OR divider
                      OrDivider(),

                      const SizedBox(height: 20),

                      // Google sign-in button
                      GoogleButton(
                        onPressed: () {
                          _showGoogleSignInDialog(context);
                        },
                      ),

                      const SizedBox(height: 20),

                      // "New to LinkedIn? Join now" text
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pushNamed(AppRoutes.signUp);
                          },
                          child: RichText(
                            text: TextSpan(
                              text: "New to LinkedIn? ",
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16,
                              ),
                              children: [
                                TextSpan(
                                  text: "Join now",
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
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

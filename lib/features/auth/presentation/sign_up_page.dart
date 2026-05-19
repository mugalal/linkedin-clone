import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/widgets/email_input_field.dart';
import 'package:project/widgets/password_input_widget.dart';
import 'package:project/widgets/text_input_widget.dart';
import 'package:project/routes/app_routes.dart';
import 'package:project/widgets/linkedin_logo.dart';
import 'package:project/features/auth/domain/auth_provider.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _userNameController = TextEditingController();

  int _currentStep = 0; // Track the current step in the sign-up process
  bool _isLoading = false;
  // In a real app, get this from recaptcha service

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _userNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // Post-frame callback to handle side-effects
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (authState.error != null && _isLoading && mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(authState.error!)));
      }
    });

    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: const LinkedInLogo(),
                    ),
                    const SizedBox(height: 50),

                    if (_currentStep == 0) _buildNameStep(),
                    if (_currentStep == 1) _buildEmailStep(),
                    if (_currentStep == 2) _buildPasswordStep(),
                  ],
                ),
              ),
            ),
            if (_isLoading || authState.isLoading)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  /// Step 1 - Enter Name
  Widget _buildNameStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Add your name", style: _titleStyle),
          const SizedBox(height: 50),

          TextInputWidget(
            hintText: "First Name",
            controller: _firstNameController,
            validator: _validateNotEmpty,
          ),
          const SizedBox(height: 20),

          TextInputWidget(
            hintText: "Last Name",
            controller: _lastNameController,
            validator: _validateNotEmpty,
          ),
          const SizedBox(height: 20),

          TextInputWidget(
            hintText: "Username",
            controller: _userNameController,
            validator: _validateNotEmpty,
          ),
          const SizedBox(height: 30),

          _buildContinueButton(() {
            if (_formKey.currentState!.validate()) {
              setState(() => _currentStep = 1);
            }
          }),
        ],
      ),
    );
  }

  /// Step 2 - Enter Email
  Widget _buildEmailStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Add your email", style: _titleStyle),
          const SizedBox(height: 50),

          EmailInputField(controller: _emailController),
          const SizedBox(height: 30),

          _buildContinueButton(() {
            if (_formKey.currentState!.validate()) {
              setState(() => _currentStep = 2);
            }
          }),
        ],
      ),
    );
  }

  /// Step 3 - Set Password & Register User
  Widget _buildPasswordStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Set your password", style: _titleStyle),
          const SizedBox(height: 50),

          TextFormField(
            controller: _emailController,
            readOnly: true,
            decoration: const InputDecoration(hintText: "Email"),
          ),
          const SizedBox(height: 20),

          PasswordInputField(controller: _passwordController),
          const SizedBox(height: 20),

          PasswordInputField(
            controller: _confirmPasswordController,
            labelText: "Confirm Password",
            validator: (value) {
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          _buildTermsAndConditions(),

          const SizedBox(height: 20),

          // Agree & Join Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25.0),
                ),
              ),
              onPressed: _isLoading ? null : () => _registerUser(),
              child: const Text(
                "Agree & Join",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Handles User Registration
  /// Handles User Registration
  void _registerUser() async {
    if (_formKey.currentState!.validate()) {
      print('start validation');
      setState(() => _isLoading = true);

      try {
        // Get the auth notifier
        final authNotifier = ref.read(authProvider.notifier);
        print('authNotifier: $authNotifier');

        // Register the user
        await authNotifier.register(
          userName: _userNameController.text.trim(),
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          confirmPassword: _confirmPasswordController.text.trim(),
        );

        print('User registered successfully');
        // Check if widget is still mounted before using BuildContext
        if (!mounted) return;

        // Set loading to false
        setState(() => _isLoading = false);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Registration successful! Please login with your credentials.",
            ),
          ),
        );

        // Navigate to login page instead of confirmation page
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      } catch (e) {
        print('Registration error: $e');
        if (!mounted) return;

        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration error: ${e.toString()}")),
        );
      }
    }
  }

  /// Validation Function - Ensure Input is Not Empty
  String? _validateNotEmpty(String? value) {
    return (value == null || value.isEmpty) ? 'Field cannot be empty' : null;
  }

  /// Terms & Conditions
  Widget _buildTermsAndConditions() {
    return Text.rich(
      TextSpan(
        text: "You agree to the LinkedIn ",
        style: const TextStyle(color: Colors.grey, fontSize: 14),
        children: [
          _linkText('User Agreement'),
          _linkText('Privacy Policy'),
          const TextSpan(text: ' and ', style: TextStyle(color: Colors.grey)),
          _linkText('Cookie Policy'),
        ],
      ),
    );
  }

  /// Creates a Continue Button
  Widget _buildContinueButton(VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.0),
          ),
        ),
        onPressed: onPressed,
        child: const Text(
          "Continue",
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }

  /// Creates a Linked Text
  TextSpan _linkText(String text) {
    return TextSpan(
      text: text,
      style: const TextStyle(fontSize: 14, color: Colors.blue),
    );
  }

  /// Title Text Style
  TextStyle get _titleStyle => const TextStyle(
    color: Colors.black,
    fontSize: 30,
    fontWeight: FontWeight.bold,
  );
}

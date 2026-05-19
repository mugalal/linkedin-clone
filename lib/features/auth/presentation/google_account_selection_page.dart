import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/routes/app_routes.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'dart:convert';

final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: ['email', 'profile'],
  serverClientId:
      '29238721488-6g2nt68be0bk4hnp2hdv0fp6rfcu7c71.apps.googleusercontent.com',
);

String? idToken; // this is the token you will get from Google

class GoogleAccountSelectionPage extends ConsumerStatefulWidget {
  const GoogleAccountSelectionPage({super.key});

  @override
  ConsumerState<GoogleAccountSelectionPage> createState() =>
      _GoogleAccountSelectionPageState();
}

class _GoogleAccountSelectionPageState
    extends ConsumerState<GoogleAccountSelectionPage> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  List<User> _cachedUsers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCachedUsers();
  }

  Future<void> _loadCachedUsers() async {
    try {
      // Try to load the current user first
      final userData = await _secureStorage.read(key: 'user_data');
      if (userData != null) {
        final data = json.decode(userData);
        final currentUser = User(
          id: data['id'] ?? '',
          email: data['email'] ?? '',
          userName: data['userName'] ?? '',
          firstName: data['firstName'] ?? '',
          lastName: data['lastName'] ?? '',
          isVerified: data['emailVerified'] ?? false,
          isLoggedIn: true,
        );

        _cachedUsers = [currentUser];
      }

      // Here you could potentially load additional cached accounts
      // if your app supports multiple account storage
    } catch (e) {
      // Handle errors silently, just show empty state
      debugPrint('Error loading cached users: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get current auth state
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "accounts.google.com",
          style: TextStyle(fontSize: 16),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey, width: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        Image.asset(
                          'assets/Google-icon.png',
                          width: 24,
                          height: 24,
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          "Sign in with Google",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      "Choose an account",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      "to continue to LinkedIn",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Show cached user accounts if available
                  if (_cachedUsers.isNotEmpty)
                    ..._cachedUsers.map(
                      (user) => Column(
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.shade700,
                              child: Text(
                                user.userName.isNotEmpty
                                    ? user.userName[0].toUpperCase()
                                    : (user.firstName.isNotEmpty
                                        ? user.firstName[0].toUpperCase()
                                        : user.email[0].toUpperCase()),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            title: Text(
                              user.userName.isNotEmpty
                                  ? user.userName
                                  : "${user.firstName} ${user.lastName}".trim(),
                            ),
                            subtitle: Text(user.email),
                            onTap: () {
                              // Log in with this account directly
                              _loginWithGoogle(user.email);
                            },
                          ),
                          const Divider(height: 1),
                        ],
                      ),
                    ),

                  // Use another account option
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey.shade200,
                      child: const Icon(
                        Icons.person_outline,
                        color: Colors.grey,
                      ),
                    ),
                    title: const Text("Use another account"),
                    onTap: () {
                      _loginWithNewGoogleAccount();
                    },
                  ),
                  const Divider(height: 1),

                  const Spacer(),

                  // Bottom language selector and links
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text("English (United Kingdom)"),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Text(
                              "Help",
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                            const SizedBox(width: 32),
                            Text(
                              "Privacy",
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                            const SizedBox(width: 32),
                            Text(
                              "Terms",
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }

  Future<void> _loginWithGoogle(String email) async {
    try {
      setState(() => _isLoading = true);

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // User canceled the sign-in
        setState(() => _isLoading = false);
        return;
      }

      final googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Failed to get Google ID token');
      }

      // Call the social login method from auth provider
      await ref.read(authProvider.notifier).socialLogin(idToken);

      // Navigate to home or relevant screen on success
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Google sign-in failed: ${e.toString()}")),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loginWithNewGoogleAccount() async {
    try {
      setState(() => _isLoading = true);

      // Force account selection by signing out first
      await _googleSignIn.signOut();

      // This will trigger the Google account selector UI
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        setState(() => _isLoading = false);
        return; // User canceled sign-in
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? newIdToken = googleAuth.idToken;

      if (newIdToken == null) {
        throw Exception('Failed to get Google ID token');
      }

      // Call the social login with the fresh token - this sends the idToken to backend
      // and receives an accessToken in return which is stored in secure storage
      await ref.read(authProvider.notifier).socialLogin(newIdToken);

      // At this point, if no exception was thrown, we should have the token from the backend
      // stored in secure storage and the auth state should be updated

      // Check if authentication was successful
      final authState = ref.read(authProvider);
      if (!authState.isAuthenticated) {
        throw Exception('Authentication failed');
      }

      // Navigate to home on success
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.home,
          (route) => false, // Clear the entire navigation stack
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Google sign-in failed: ${e.toString()}")),
        );
        setState(() => _isLoading = false);
      }
    }
  }
}

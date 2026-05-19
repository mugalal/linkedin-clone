import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as dev;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as ref;
import 'package:project/core/services/profilepage_api.dart';
import 'package:project/provider/profile_provider.dart';
import 'dart:convert';
import '../data/auth_repository.dart';
import '../domain/auth_repository_interface.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/services/auth_service.dart';
import 'dart:async';

// Define a User entity
class User {
  final String id;
  final String email;
  final String userName;
  final String firstName;
  final String lastName;
  final bool isVerified;
  final bool isLoggedIn;

  User({
    required this.id,
    required this.email,
    required this.userName,
    this.firstName = '',
    this.lastName = '',
    this.isVerified = false,
    this.isLoggedIn = false,
  });
}

// Auth State
class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;
  final String? token; // Add this field

  AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
    this.token,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final IAuthRepository _authRepository;
  final FlutterSecureStorage _secureStorage;
  final Ref ref;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  Timer? _expiryTimer;
  bool _isTokenExpirationError(String errorMessage) {
    return errorMessage.toLowerCase().contains('expired') ||
        errorMessage.toLowerCase().contains('jwt expired') ||
        errorMessage.toLowerCase().contains('token expired') ||
        errorMessage.toLowerCase().contains('invalid token');
  }

  Future<bool> _handlePossibleTokenExpiration(dynamic error) async {
    final errorStr = error.toString();
    if (_isTokenExpirationError(errorStr)) {
      dev.log("🔒 Token expired, logging out user", name: "Auth Debug");
      await logout();
      return true;
    }
    return false;
  }

  AuthNotifier(
    this._authRepository,
    this._secureStorage,
    this.ref, // Add this parameter
  ) : super(AuthState()) {
    _autoLogin();
  }

  // In auth_provider.dart in the AuthNotifier class:
  Future<void> _startExpiryTimer(String token) async {
    final parts = token.split('.');
    if (parts.length != 3) return;
    final payload = json.decode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    if (payload['exp'] is int) {
      final expiry = DateTime.fromMillisecondsSinceEpoch(payload['exp'] * 1000);
      final delay = expiry.difference(DateTime.now());
      _expiryTimer?.cancel();
      _expiryTimer = Timer(delay, () {
        logout();
        dev.log("🔒 Auto-logout: Token expired at $expiry", name: "Auth Debug");
      });
    }
  }

  Future<void> _autoLogin() async {
    try {
      state = state.copyWith(isLoading: true);

      final token = await _secureStorage.read(key: 'auth_token');
      final userData = await _secureStorage.read(key: 'user_data');

      if (token != null && userData != null) {
        // Verify token validity before proceeding
        if ((_authRepository as AuthRepository).isTokenExpired(token)) {
          dev.log("🔒 Auto-login failed: Token expired", name: "Auth Debug");
          await logout();
          state = state.copyWith(isLoading: false);
          return;
        }

        // Set up the expiry timer
        _startExpiryTimer(token);

        final user = _parseUserData(userData);
        (_authRepository).setToken(token);

        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      // Handle token expiration first
      if (await _handlePossibleTokenExpiration(e)) {
        return; // Already logged out
      }

      state = state.copyWith(
        isLoading: false,
        error: 'Auto-login failed: ${e.toString()}',
      );
    }
  }

  Future<void> someApiMethod() async {
    try {
      state = state.copyWith(isLoading: true);
      // API call here
      state = state.copyWith(isLoading: false);
    } catch (e) {
      // Handle token expiration first
      if (await _handlePossibleTokenExpiration(e)) {
        return; // Already logged out
      }

      state = state.copyWith(
        isLoading: false,
        error: 'Operation failed: ${e.toString()}',
      );
    }
  }

  User _parseUserData(String userData) {
    final data = json.decode(userData);
    return User(
      id: data['id'] ?? '',
      email: data['email'] ?? '',
      userName: data['userName'] ?? '',
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      isVerified: data['emailVerified'] ?? false,
      isLoggedIn: true,
    );
  }

  Future<void> socialLogin(String idToken) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Step 1: Send the idToken to backend to get app accessToken
      final accessToken = await _authRepository.socialLoginGoogle(idToken);
      await _startExpiryTimer(accessToken);

      // Step 2: Decode the accessToken
      final parts = accessToken.split('.');
      if (parts.length != 3) {
        throw Exception('Invalid JWT token format');
      }

      final payload = json.decode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );

      final userData = {
        'id': payload['id'] ?? payload['sub'],
        'email': payload['email'],
        'userName': payload['userName'] ?? '',
        'firstName': payload['firstName'] ?? payload['given_name'] ?? '',
        'lastName': payload['lastName'] ?? payload['family_name'] ?? '',
        'emailVerified':
            payload['emailVerified'] ?? payload['email_verified'] ?? true,
      };

      // Step 3: Save the session securely
      await _secureStorage.write(key: 'auth_token', value: accessToken);
      await _secureStorage.write(
        key: 'user_data',
        value: json.encode(userData),
      );

      // Step 4: Update authProvider state
      final user = User(
        id: userData['id'],
        email: userData['email'],
        userName: userData['userName'],
        firstName: userData['firstName'],
        lastName: userData['lastName'],
        isVerified: userData['emailVerified'],
        isLoggedIn: true,
      );

      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Social login failed: ${e.toString()}',
      );
    }
  }

  // In AuthNotifier class of auth_provider.dart

  // Modify the login method to handle potentially different token field names
  Future<void> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final token = await _authRepository.login(email, password);

      // Store token in secure storage
      await _secureStorage.write(key: 'auth_token', value: token);
      await _startExpiryTimer(token);

      // Extract and store user info from token
      final parts = token.split('.');
      if (parts.length == 3) {
        final payload = json.decode(
          utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
        );

        final userData = {
          'id':
              payload['id'] ??
              payload['sub'], // Handle different ID field names
          'email': payload['email'],
          'userName':
              payload['userName'] ?? '', // May not be available in token
          'firstName': payload['firstName'] ?? payload['given_name'] ?? '',
          'lastName': payload['lastName'] ?? payload['family_name'] ?? '',
          'emailVerified':
              payload['emailVerified'] ?? payload['email_verified'] ?? true,
        };

        await _secureStorage.write(
          key: 'user_data',
          value: json.encode(userData),
        );

        final user = User(
          id: userData['id'],
          email: userData['email'],
          userName: userData['userName'],
          firstName: userData['firstName'],
          lastName: userData['lastName'],
          isVerified: userData['emailVerified'],
          isLoggedIn: true,
        );

        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );
        await rehydrateUser();
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Login failed: ${e.toString()}',
      );
    }
  }

  Future<void> register({
    required String userName,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _authRepository.register(
        userName: userName,
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      final profileNotifier = ref.read(profileProvider.notifier);
      // Ensure userName is unique and not derived from firstName
      final uniqueUserName =
          userName.isEmpty
              ? '${firstName.toLowerCase()}.${lastName.toLowerCase()}.${DateTime.now().millisecondsSinceEpoch % 10000}'
              : userName;
      await profileNotifier.createDefaultProfile(
        email: email,
        firstName: firstName,
        lastName: lastName,
        userName: uniqueUserName,
      );
      final token = await _authRepository.login(email, password);
      await _secureStorage.write(key: 'auth_token', value: token);
      await _startExpiryTimer(token);
      final userData = {
        'id': _extractUserIdFromToken(token),
        'email': email,
        'userName': userName, // Keep username separate
        'firstName': firstName, // Keep first name separate
        'lastName': lastName, // Keep last name separate
        'emailVerified': false,
      };
      await _secureStorage.write(
        key: 'user_data',
        value: json.encode(userData),
      );

      await login(email, password);
      dev.log(
        'Logged in after registration, authUser: ${state.user?.firstName} ${state.user?.lastName}',
        name: 'Auth Debug',
      );
      await profileNotifier.fetchProfile();
      dev.log(
        'Profile fetched after registration: ${profileNotifier.state.firstName} ${profileNotifier.state.lastName}',
        name: 'Auth Debug',
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Registration failed: ${e.toString()}',
      );
      dev.log("❌ Registration error: ${e.toString()}", name: "Auth Debug");
    }
  }

  String _extractUserIdFromToken(String token) {
    final parts = token.split('.');
    if (parts.length != 3) throw Exception('Invalid token format');

    final payload = json.decode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );

    return payload['id'] ?? payload['sub'];
  }

  Future<void> rehydrateUser() async {
    await _autoLogin();
  }

  Future<void> forgotPassword(String email) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      await _authRepository.forgotPassword(email);

      state = state.copyWith(isLoading: false);
      dev.log("✅ Password reset email sent to $email", name: "Auth Debug");
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Forgot password failed: ${e.toString()}',
      );
    }
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      await _authRepository.resetPassword(
        token: token,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      state = state.copyWith(isLoading: false);
      dev.log("✅ Password reset successful", name: "Auth Debug");
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Reset password failed: ${e.toString()}',
      );
    }
  }

  Future<void> verifyEmail(String verificationToken) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      await _authRepository.verifyEmail(verificationToken);

      // Update user verification status if user is loaded
      if (state.user != null) {
        final updatedUser = User(
          id: state.user!.id,
          email: state.user!.email,
          userName: state.user!.userName,
          firstName: state.user!.firstName,
          lastName: state.user!.lastName,
          isVerified: true,
          isLoggedIn: state.user!.isLoggedIn,
        );

        state = state.copyWith(user: updatedUser, isLoading: false);
      } else {
        state = state.copyWith(isLoading: false);
      }

      dev.log("✅ Email verified successfully", name: "Auth Debug");
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Email verification failed: ${e.toString()}',
      );
    }
  }

  Future<void> resendVerificationEmail(String email) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      await _authRepository.resendVerificationEmail(email);

      state = state.copyWith(isLoading: false);
      dev.log("✅ Verification email resent to $email", name: "Auth Debug");
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Resend verification email failed: ${e.toString()}',
      );
    }
  }

  Future<void> updateEmail(String newEmail) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      if (state.user == null) {
        throw Exception('User not logged in');
      }

      final token = await _secureStorage.read(key: 'auth_token');
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      await _authRepository.updateEmail(
        userId: state.user!.id,
        token: token,
        newEmail: newEmail,
      );

      // Update user data in state and storage
      final updatedUser = User(
        id: state.user!.id,
        email: newEmail,
        userName: state.user!.userName,
        firstName: state.user!.firstName,
        lastName: state.user!.lastName,
        isVerified: state.user!.isVerified,
        isLoggedIn: state.user!.isLoggedIn,
      );

      // Update secure storage
      final userData = await _secureStorage.read(key: 'user_data');
      if (userData != null) {
        final data = json.decode(userData);
        data['email'] = newEmail;
        await _secureStorage.write(key: 'user_data', value: json.encode(data));
      }

      state = state.copyWith(user: updatedUser, isLoading: false);

      dev.log("✅ Email updated to $newEmail", name: "Auth Debug");
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Update email failed: ${e.toString()}',
      );
    }
  }

  Future<void> updateUsername(String newUsername) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      if (state.user == null) {
        throw Exception('User not logged in');
      }

      final token = await _secureStorage.read(key: 'auth_token');
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      await _authRepository.updateUsername(
        userId: state.user!.id,
        token: token,
        newUsername: newUsername,
      );

      // Update user data in state and storage
      final updatedUser = User(
        id: state.user!.id,
        email: state.user!.email,
        userName: newUsername,
        firstName: state.user!.firstName,
        lastName: state.user!.lastName,
        isVerified: state.user!.isVerified,
        isLoggedIn: state.user!.isLoggedIn,
      );

      // Update secure storage
      final userData = await _secureStorage.read(key: 'user_data');
      if (userData != null) {
        final data = json.decode(userData);
        data['userName'] = newUsername;
        await _secureStorage.write(key: 'user_data', value: json.encode(data));
      }

      state = state.copyWith(user: updatedUser, isLoading: false);

      dev.log("✅ Username updated to $newUsername", name: "Auth Debug");
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Update username failed: ${e.toString()}',
      );
    }
  }

  // In auth_provider.dart, modify the updatePassword method
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final token = await _secureStorage.read(key: 'auth_token');
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      await _authRepository.updatePassword(
        token: token,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      // Re-authenticate with new credentials
      if (state.user != null) {
        try {
          // Get the current email
          final email = state.user!.email;

          // Log in again with the new password to refresh token
          await login(email, newPassword);

          dev.log(
            "✅ Credentials refreshed after password update",
            name: "Auth Debug",
          );
        } catch (authError) {
          // Just log the error but don't throw - password was updated successfully
          dev.log(
            "⚠️ Token refresh failed after password update: $authError",
            name: "Auth Debug",
          );
        }
      }

      state = state.copyWith(isLoading: false);
      dev.log("✅ Password updated successfully", name: "Auth Debug");
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Update password failed: ${e.toString()}',
      );
    }
  }

  Future<void> deleteAccount(String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      if (state.user == null) {
        throw Exception('User not logged in');
      }

      final token = await _secureStorage.read(key: 'auth_token');
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // First verify password (this check would have to be implemented server-side)
      await _authRepository.deleteAccount(userId: state.user!.id, token: token);

      // Clear secure storage
      await _secureStorage.delete(key: 'auth_token');
      await _secureStorage.delete(key: 'user_data');

      state = state.copyWith(
        user: null,
        isAuthenticated: false,
        isLoading: false,
      );

      dev.log("✅ Account deleted successfully", name: "Auth Debug");
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Delete account failed: ${e.toString()}',
      );
    }
  }

  Future<void> logout() async {
    _expiryTimer?.cancel();

    try {
      // Clear secure storage
      await _secureStorage.delete(key: 'auth_token');
      await _secureStorage.delete(key: 'user_data');

      state = state.copyWith(user: null, isAuthenticated: false);

      dev.log("✅ Logged out successfully", name: "Auth Debug");
    } catch (e) {
      state = state.copyWith(error: 'Logout failed: ${e.toString()}');
    }
  }
}

// Providers
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = ref.read(authRepositoryProvider);
  final secureStorage = ref.read(secureStorageProvider);
  return AuthNotifier(authRepository, secureStorage, ref); // Pass ref here
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});

final userProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

final userIdProvider = Provider<String?>((ref) {
  final user = ref.watch(userProvider);
  return user?.id;
});

final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  return AuthRepository(userSessionService: userSessionService);
});

final currentUserIdProvider = Provider<String?>((ref) {
  final user = ref.watch(userProvider);
  return user?.id;
});

final userSessionServiceProvider = Provider<UserSessionService>((ref) {
  return UserSessionService(); // or however you initialize it
});

final authTokenProvider = Provider<Future<String?>>((ref) {
  return ref
      .watch(authProvider.notifier)
      ._secureStorage
      .read(key: 'auth_token');
});

final authTokenFutureProvider = FutureProvider<String?>((ref) async {
  return ref.watch(authTokenProvider);
});

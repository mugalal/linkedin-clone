import '../data/models/user_model.dart';

abstract class IAuthRepository {
  Future<String> login(String email, String password);

  Future<void> forgotPassword(String email);

  Future<void> resetPassword({
    required String token,
    required String newPassword,
    required String confirmPassword,
  });

  Future<void> updatePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  });
  Future<String> socialLoginGoogle(String idToken);
  Future<UserModel> register({
    required String userName,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
  });
  Future<void> saveToken(String token);
  Future<String?> getToken();

  Future<void> verifyEmail(String verificationToken);

  Future<void> resendVerificationEmail(String email);

  Future<void> updateEmail({
    required String userId,
    required String token,
    required String newEmail,
  });

  Future<void> updateUsername({
    required String userId,
    required String token,
    required String newUsername,
  });

  Future<void> deleteAccount({required String userId, required String token});
}

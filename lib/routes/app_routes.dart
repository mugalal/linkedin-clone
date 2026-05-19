import 'package:flutter/material.dart';
import 'package:project/features/auth/presentation/google_auth_processing_screen.dart';
import 'package:project/features/auth/presentation/reset_password_page.dart';
import 'package:project/features/messaging_comm/presentation/screens/messages_screen.dart';
import 'package:project/features/messaging_comm/presentation/screens/new_conversation_screen.dart';
import 'package:project/features/posts/screens/edit_post_screen.dart';
import 'package:project/features/posts/screens/post_detail_screen.dart';
import 'package:project/features/posts/screens/home_screen.dart';
import 'package:project/features/posts/widgets/comment_section.dart';
import 'package:project/jobs_hiring/presentation/pages/job_details_page.dart';
import 'package:project/jobs_hiring/presentation/pages/saved_jobs_page.dart';
import 'package:project/presentation/connections/connections_list_screen.dart';
import 'package:project/presentation/connections/connections_request_screen.dart';
import 'package:project/presentation/profile_page/company_page_user.dart';
import 'package:project/presentation/profile_page/networks.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/auth/presentation/onboarding_screen.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/sign_up_page.dart';
import '../features/auth/presentation/forgot_password_page.dart';
import '../features/auth/presentation/confirm_email_page.dart';
import '../presentation/company_profile/company_profile.dart';
import '../features/auth/presentation/google_account_selection_page.dart';
import '../features/auth/presentation/google_confirmation_page.dart';
import '../features/auth/presentation/settings_page.dart';
import '../features/auth/presentation/update_username_page.dart';
import '../features/auth/presentation/update_email_page.dart';
import '../features/auth/presentation/update_password_page.dart';
import '../features/auth/presentation/delete_account_page.dart';
import '../presentation/profile_page/profile_page.dart';
import '../widgets/error_screen.dart';
import '../widgets/create_com_form.dart';
import '../features/posts/screens/create_post_screen.dart';
import '../features/posts/screens/saved_posts_screen.dart';
import '../features/search/screens/search_screen.dart';
import '../features/jobs/screens/jobs_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/posts/models/post.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String signUp = '/sign-up';
  static const String confirmEmail = '/confirm-email';
  static const String googleAuthProcessing = '/google-auth-processing';
  static const String chooseGoogleAccount = '/choose-google-account';
  static const String confirmGoogleSignIn = '/confirm-google-sign-in';
  static const String home = '/home';
  static const String settings = '/settings';
  static const String updateUsername = '/update-username';
  static const String updateEmail = '/update-email';
  static const String updatePassword = '/update-password';
  static const String deleteAccount = '/delete-account';
  static const String companyProfile = '/company-profile'; // Admin POV
  static const String userCompanyProfile = '/user-company-profile'; // User POV
  static const String createCompanyProfile = '/create-company-profile';
  static const String profile = '/profile';
  static const String back = '/home';
  static const String createPost = '/create-post';
  static const String editPost = '/edit-post';
  static const String postDetail = '/post-detail';
  static const String savedPosts = '/saved-posts';
  static const String messages = '/messages';
  static const String search = '/search';
  static const String jobs = '/jobs';
  static const String jobDetails = '/job-details';
  static const String notifications = '/notifications';
  static const String connectionsList = '/connections-list-screen';
  static const String connectionRequests = '/connection-requests';
  static const String commentSection = '/comment-section';
  static const String newConversation = '/new-Conversation';
  static const String savedJobs =
      '/saved-jobs'; // New route for SavedJobsScreen
  static const String companyUser = '/company-user';

  static Map<String, WidgetBuilder> get routes => {
    splash: (context) => const SplashScreen(),
    onboarding: (context) => const OnboardingScreen(),
    login: (context) => const LoginPage(),
    forgotPassword: (context) => ForgotPasswordPage(),
    resetPassword: (context) => _buildResetPasswordScreen(context),
    signUp: (context) => const SignUpPage(),
    confirmEmail: (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map?;
      if (args != null && args.containsKey('email')) {
        return ConfirmEmailPage(
          email: args['email'] as String,
          password: args['password'] as String,
        );
      }
      return const ErrorScreen(message: 'Email not provided for verification');
    },
    chooseGoogleAccount: (context) => const GoogleAccountSelectionPage(),
    googleAuthProcessing: (context) => const GoogleAuthProcessingScreen(),
    confirmGoogleSignIn: (context) => const GoogleConfirmationPage(),
    home: (context) => const HomeScreen(),
    settings: (context) => const SettingsPage(),
    companyProfile: (context) => _buildCompanyProfileScreen(context),
    userCompanyProfile: (context) => _buildUserCompanyProfileScreen(context),
    createCompanyProfile:
        (context) => _buildCreateCompanyProfileScreen(context),
    updateUsername: (context) => _buildUpdateUsernameScreen(context),
    updateEmail: (context) => _buildUpdateEmailScreen(context),
    updatePassword: (context) => _buildUpdatePasswordScreen(context),
    deleteAccount: (context) => _buildDeleteAccountScreen(context),
    profile: (context) => _buildProfileScreen(context),
    createPost: (context) => const CreatePostScreen(),
    editPost: (context) {
      final post = ModalRoute.of(context)!.settings.arguments as Post;
      return EditPostScreen(post: post);
    },
    postDetail: (context) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      return PostDetailScreen(
        postId: args['postId'] as String,
        post: args['post'] as Post,
      );
    },
    savedPosts: (context) => const SavedPostsScreen(),
    messages: (context) => const MessagesScreen(),
    search: (context) => const SearchScreen(),
    jobs: (context) => _buildJobsScreen(context),
    jobDetails: (context) => _buildJobDetailsScreen(context),
    notifications: (context) => const NotificationsScreen(),
    connectionsList: (context) => _buildConnectionsListScreen(context),
    connectionRequests: (context) => const ConnectionRequestsScreen(),
    commentSection: (context) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      return CommentSection(post: args['post'] as Post);
    },
    newConversation: (context) => const NewConversationScreen(),
    savedJobs: (context) => _buildSavedJobsScreen(context),
    companyUser: (context) => _buildUserCompanyProfileScreen(context),
  };

  static Widget _buildCompanyProfileScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null &&
        args.containsKey('userId') &&
        args.containsKey('token')) {
      return CompanyProfileScreen(
        userId: args['userId'] as String,
        token: args['token'] as String,
        justCreated: args['justCreated'] as bool? ?? false,
      );
    }
    return const ErrorScreen(
      message: 'User ID or token not provided for company profile',
    );
  }

  static Widget _buildResetPasswordScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    return ResetPasswordPage(token: args?['token']?.toString());
  }

  static Widget _buildUserCompanyProfileScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null &&
        args.containsKey('companyId') &&
        args.containsKey('token') &&
        args.containsKey('userId')) {
      return CompanyProfilePage(
        companyId: args['companyId'] as String,
        token: args['token'] as String,
        userId: args['userId'] as String,
      );
    }
    return const ErrorScreen(
      message:
          'Company ID, token, or userId not provided for user company profile',
    );
  }

  static Widget _buildCreateCompanyProfileScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null &&
        args.containsKey('userId') &&
        args['userId'] is String &&
        args['userId'].isNotEmpty) {
      return CompanyRegistrationScreen(
        userId: args['userId'] as String,
        onProfileCreated: args['onProfileCreated'] as Function(bool)?,
      );
    }
    return const ErrorScreen(
      message: 'Valid user ID not provided for company profile creation',
    );
  }

  static Widget _buildUpdateUsernameScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null &&
        args.containsKey('username') &&
        args.containsKey('email')) {
      return UpdateUsernameScreen(
        currentUsername: args['username']?.toString() ?? "",
        email: args['email']?.toString() ?? "",
      );
    }
    return const UpdateUsernameScreen(currentUsername: "", email: "");
  }

  static Widget _buildUpdateEmailScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('email')) {
      return UpdateEmailScreen(currentEmail: args['email']?.toString() ?? "");
    }
    return const UpdateEmailScreen(currentEmail: "");
  }

  static Widget _buildUpdatePasswordScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('email')) {
      return UpdatePasswordScreen(email: args['email']?.toString() ?? "");
    }
    return const UpdatePasswordScreen(email: "");
  }

  static Widget _buildDeleteAccountScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('email')) {
      return DeleteAccountScreen(email: args['email']?.toString() ?? "");
    }
    return const DeleteAccountScreen(email: "");
  }

  static Widget _buildJobDetailsScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final jobId = args?['jobId'] as String? ?? args?['job']?.id?.toString();
    final token = args?['token'] as String?;
    if (jobId != null && token != null) {
      return JobDetailsPage(jobId: jobId, token: token);
    }
    return const ErrorScreen(
      message: 'Job ID or token not provided for job details',
    );
  }

  static Widget _buildJobsScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final token = args?['token'] as String?;
    if (token != null) {
      return JobsScreen(token);
    }
    return const ErrorScreen(message: 'Token not provided for jobs screen');
  }

  static Widget _buildConnectionsListScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('userId')) {
      return NetworkScreen(
        userId: args['userId'] as String,
        showHeader: args['showHeader'] as bool? ?? true,
        showConnections: args['showConnections'] as bool? ?? true,
      );
    }
    return const ErrorScreen(
      message: 'Required data not provided for connections list',
    );
  }

  static Widget _buildSavedJobsScreen(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final token = args?['token'] as String?;
    if (token != null) {
      return SavedJobsScreen(token: token);
    }
    return const ErrorScreen(
      message: 'Token not provided for saved jobs screen',
    );
  }

  static Widget _buildProfileScreen(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      return ProfilePage(userId: args);
    }
    return const ErrorScreen(message: 'User ID not provided for profile');
  }

  static Future<void> navigateToMessages(BuildContext context) async {
    await Navigator.pushNamed(context, messages);
  }

  static Future<void> navigateToNewConversation(BuildContext context) async {
    await Navigator.pushNamed(context, newConversation);
  }

  static Future<void> navigateToCreateCompanyProfile(
    BuildContext context,
    String userId,
  ) async {
    if (userId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User ID is required')));
      return;
    }
    await Navigator.pushNamed(
      context,
      createCompanyProfile,
      arguments: {'userId': userId},
    );
  }

  static Future<T?> push<T extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.pushNamed(context, routeName, arguments: arguments);
  }

  static Future<T?> pushReplacement<T extends Object?, TO extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
    TO? result,
  }) {
    return Navigator.pushReplacementNamed(
      context,
      routeName,
      arguments: arguments,
      result: result,
    );
  }

  static void pop<T extends Object?>(BuildContext context, [T? result]) {
    Navigator.pop(context, result);
  }
}

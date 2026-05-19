import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/auth/presentation/premium/cancel_subscription_page.dart';
import 'package:project/features/auth/presentation/premium/premium_query1.dart';
import '/features/auth/presentation/update_username_page.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import '/features/auth/presentation/update_password_page.dart';
import '/features/auth/presentation/update_email_page.dart';
import '/features/auth/presentation/delete_account_page.dart';
import 'package:project/routes/app_routes.dart';
import 'package:project/features/admin/data/admin_users.dart';
import '/features/admin/presentation/admin_panel_screen.dart'; // Import AdminPanelScreen

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("No user logged in")));
    }

    // LinkedIn exact color scheme
    final linkedInBlue = Color(0xFF0077B5);
    final linkedInLightGray = Color(0xFFF1F3F5);
    final linkedInMediumGray = Color(0xFFE6E9EC);
    final linkedInDarkGray = Color(0xFF666666);
    final linkedInErrorRed = Color(0xFFD11124);
    final linkedInBlack = Colors.black; // Define the missing color

    final isAdmin = AdminUsers.adminEmails.contains(user.email);

    return Scaffold(
      backgroundColor: linkedInLightGray,
      appBar: AppBar(
        title: const Text(
          "Settings",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 18,
          ),
        ),
        backgroundColor: linkedInBlue,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Profile section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 16.0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: linkedInBlue.withOpacity(0.1),
                  child: Text(
                    user.userName.isNotEmpty
                        ? user.userName[0].toUpperCase()
                        : "U",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: linkedInBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.userName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: linkedInBlack,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: TextStyle(fontSize: 14, color: linkedInDarkGray),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Account settings section
          Container(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    top: 16,
                    right: 16,
                    bottom: 4,
                  ),
                  child: Text(
                    "Account preferences",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: linkedInBlack,
                    ),
                  ),
                ),
                _buildSettingOption(
                  context,
                  "Update Username",
                  Icons.person,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => UpdateUsernameScreen(
                            currentUsername: user.userName,
                            email: user.email,
                          ),
                    ),
                  ),
                  linkedInBlack,
                  linkedInDarkGray,
                ),
                Divider(height: 1, indent: 56, color: linkedInMediumGray),
                _buildSettingOption(
                  context,
                  "Update Email",
                  Icons.email,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) =>
                              UpdateEmailScreen(currentEmail: user.email),
                    ),
                  ),
                  linkedInBlack,
                  linkedInDarkGray,
                ),
                Divider(height: 1, indent: 56, color: linkedInMediumGray),
                _buildSettingOption(
                  context,
                  "Update Password",
                  Icons.lock,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => UpdatePasswordScreen(email: user.email),
                    ),
                  ),
                  linkedInBlack,
                  linkedInDarkGray,
                ),
                if (isAdmin)
                  Column(
                    children: [
                      Divider(height: 1, indent: 56, color: linkedInMediumGray),
                      _buildSettingOption(
                        context,
                        "Admin Panel",
                        Icons.admin_panel_settings,
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AdminPanelScreen(),
                          ),
                        ),
                        linkedInBlack,
                        linkedInDarkGray,
                      ),
                    ],
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Premium section
          Container(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    top: 16,
                    right: 16,
                    bottom: 4,
                  ),
                  child: Text(
                    "Subscription management",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: linkedInBlack,
                    ),
                  ),
                ),
                _buildSettingOption(
                  context,
                  "Try Premium",
                  Icons.attach_money,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PremiumQuery1()),
                  ),
                  linkedInBlack,
                  linkedInDarkGray,
                ),
                Divider(height: 1, indent: 56, color: linkedInMediumGray),
                _buildSettingOption(
                  context,
                  "Cancel Premium",
                  Icons.cancel_presentation,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CancelSubscriptionPage(),
                    ),
                  ),
                  linkedInBlack,
                  linkedInDarkGray,
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Delete Account section (moved outside the Premium section)
          Container(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 8),
            child: _buildSettingOption(
              context,
              "Delete Account",
              Icons.delete_forever,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DeleteAccountScreen(email: user.email),
                ),
              ),
              linkedInErrorRed,
              linkedInDarkGray,
              isDestructive: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingOption(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
    Color textColor,
    Color arrowColor, {
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? Color(0xFFD11124) : Color(0xFF0077B5),
              size: 22,
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isDestructive ? FontWeight.w500 : FontWeight.w400,
                  color: isDestructive ? Color(0xFFD11124) : textColor,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: arrowColor, size: 18),
          ],
        ),
      ),
    );
  }
}

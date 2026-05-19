import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../../../../core/services/auth_service.dart';

class CancelSubscriptionPage extends ConsumerStatefulWidget {
  const CancelSubscriptionPage({super.key});

  @override
  ConsumerState<CancelSubscriptionPage> createState() =>
      _CancelSubscriptionPageState();
}

class _CancelSubscriptionPageState
    extends ConsumerState<CancelSubscriptionPage> {
  bool isLoading = true;
  bool isPremium = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    final apiUrl = dotenv.env['API_URL'];
    final token = await UserSessionService().token;
    print('Token: $token');
    print('API URL: $apiUrl');

    if (token == null || token.isEmpty) {
      setState(() {
        errorMessage = 'No auth token found.';
        isLoading = false;
      });
      return;
    }
    try {
      final response = await http.get(
        Uri.parse('$apiUrl/api/profiles/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final profile = data['profile'];
        setState(() {
          isPremium = profile['is_premium'] == true;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load profile: ${response.body}';
          print(errorMessage);
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  Future<void> cancelSubscription() async {
    final apiUrl = dotenv.env['API_URL'];
    final token = await UserSessionService().token;

    final response = await http.post(
      Uri.parse('$apiUrl/api/payments/cancel-subscription'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subscription canceled successfully.')),
      );
      setState(() => isPremium = false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to cancel: ${response.body}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (errorMessage != null) {
      return Scaffold(body: Center(child: Text(errorMessage!)));
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A66C2),
        title: const Text(
          'Subscription Settings',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child:
            isPremium
                ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.workspace_premium,
                          color: Color(0xFFFFD700),
                          size: 30,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Premium Membership',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0A66C2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'You are subscribed to Premium. Enjoy full access to all features.',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder:
                              (context) => AlertDialog(
                                title: const Text('Cancel Subscription'),
                                content: const Text(
                                  'Are you sure you want to cancel your premium subscription?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed:
                                        () => Navigator.pop(context, false),
                                    child: const Text('No'),
                                  ),
                                  TextButton(
                                    onPressed:
                                        () => Navigator.pop(context, true),
                                    child: const Text('Yes'),
                                  ),
                                ],
                              ),
                        );

                        if (confirm == true) {
                          await cancelSubscription();
                        }
                      },
                      icon: const Icon(Icons.cancel, color: Colors.yellow),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF0A66C2).withOpacity(0.5),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 24,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      label: const Text(
                        'Cancel Subscription',
                        style: TextStyle(fontSize: 16, color: Colors.yellow),
                      ),
                    ),
                  ],
                )
                : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'You are not a premium user.',
                        style: TextStyle(fontSize: 18, color: Colors.black87),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Upgrade to Premium to unlock exclusive features.',
                        style: TextStyle(fontSize: 14, color: Colors.black54),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
      ),
    );
  }
}
